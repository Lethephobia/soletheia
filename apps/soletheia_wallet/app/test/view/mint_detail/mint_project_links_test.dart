import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/mint_detail/mint_detail_view_model.dart';
import 'package:soletheia/view/mint_detail/mint_detail_view_state.dart';
import 'package:soletheia/view/mint_detail/mint_project_link_brand.dart';
import 'package:soletheia/view/mint_detail/mint_project_links.dart';

void main() {
  final mint = MintAccount(
    lamports: Lamports(BigInt.zero),
    data: AccountData(Uint8List(0)),
    address: MintAccountAddress(AccountAddress(Uint8List(32))),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
  );

  Future<void> showLinks(
    WidgetTester tester,
    TokenOffchainMetadataExtensions extensions, {
    Brightness brightness = Brightness.light,
  }) async {
    final container = ProviderContainer.test(
      overrides: [
        mintDetailViewModelProvider(mint).overrideWithValue(
          MintDetailViewState(
            offchain: TokenOffchainMetadata(
              json: const TokenMetadataJson('{}'),
              extensions: extensions,
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: MintProjectLinks(mint: mint)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (brightness, variant) in [
    (Brightness.light, 'black'),
    (Brightness.dark, 'white'),
  ]) {
    testWidgets('uses $variant logos and wraps links on narrow screens', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      tester.view.physicalSize = const Size(320, 640);
      await showLinks(
        tester,
        TokenOffchainMetadataExtensions(
          website: TokenExternalUri(Uri.https('www.example.org', '/home')),
          twitter: TokenExternalUri(Uri.https('x.com', '/project')),
          discord: TokenExternalUri(Uri.https('discord.gg', '/project')),
          github: TokenExternalUri(Uri.https('github.com', '/project/sdk')),
        ),
        brightness: brightness,
      );
      for (final (service, label) in [
        ('X', '@project'),
        ('Discord', 'project'),
        ('GitHub', 'project/sdk'),
      ]) {
        final logo = tester.widget<Image>(
          find.descendant(
            of: find.widgetWithText(Tooltip, label),
            matching: find.byType(Image),
          ),
        );
        final asset = (logo.image as ResizeImage).imageProvider as AssetImage;
        expect(
          asset.assetName,
          'assets/project_links/${service.toLowerCase()}_$variant.png',
        );
        expect(logo.color, isNull);
        expect(logo.semanticLabel, service);
      }
      final websiteIcon = find.byIcon(Icons.link);
      final website = find.text('example.org');
      final iconColor =
          tester.widget<Icon>(websiteIcon).color ??
          IconTheme.of(tester.element(websiteIcon)).color;
      expect(
        iconColor,
        DefaultTextStyle.of(tester.element(website)).style.color,
      );
      final github = find.text('project/sdk');
      for (final width in [320.0, 1000.0, 320.0]) {
        tester.view.physicalSize = Size(width, 640);
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(github).dy > tester.getCenter(website).dy,
          width == 320,
        );
      }
    });
  }

  testWidgets('truncates long labels but keeps the full URL for hover', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repo = 'project/${'example-' * 10}sdk';
    final url = Uri.https('github.com', '/$repo', {'tab': 'readme'});
    await showLinks(
      tester,
      TokenOffchainMetadataExtensions(github: TokenExternalUri(url)),
    );
    final label = tester.widget<Text>(find.text(repo));
    expect(label.maxLines, 1);
    expect(label.overflow, TextOverflow.ellipsis);
    expect(find.byTooltip(url.toString()), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'extracts account names or falls back to the host for non-profile URLs',
    () {
      for (final (brand, url, expected) in [
        (
          MintProjectLinkBrand.x,
          'https://twitter.com/JupiterExchange/?lang=en',
          '@JupiterExchange',
        ),
        (MintProjectLinkBrand.x, 'https://x.com/%FF', 'x.com'),
        (MintProjectLinkBrand.x, 'https://x.com/intent/tweet', 'x.com'),
        (MintProjectLinkBrand.x, 'https://x.com/bad%2Fhandle', 'x.com'),
        (
          MintProjectLinkBrand.telegram,
          'https://t.me/s/JupNews/12',
          '@JupNews',
        ),
        (MintProjectLinkBrand.telegram, 'https://t.me/+private', 't.me'),
        (MintProjectLinkBrand.discord, 'https://discord.com/invite/jup', 'jup'),
        (
          MintProjectLinkBrand.discord,
          'https://discord.com/channels/123',
          'discord.com',
        ),
        (MintProjectLinkBrand.github, 'https://github.com/jup-ag/', 'jup-ag'),
        (
          MintProjectLinkBrand.github,
          'https://github.com/jup-ag/sdk/tree/main',
          'jup-ag/sdk',
        ),
        (MintProjectLinkBrand.github, 'https://github.com/', 'github.com'),
      ]) {
        expect(brand.labelFor(Uri.parse(url)), expected, reason: url);
      }
    },
  );

  testWidgets('exposes unexpected hosts without branding', (tester) async {
    await showLinks(
      tester,
      TokenOffchainMetadataExtensions(
        twitter: TokenExternalUri(
          Uri.parse('https://x.com.example.org/project'),
        ),
        github: TokenExternalUri(
          Uri.parse('https://github.com@other.test/project'),
        ),
        discord: TokenExternalUri(Uri.parse('https://github.com/project')),
      ),
    );
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.open_in_new), findsNWidgets(3));
    expect(find.text('x.com.example.org'), findsOneWidget);
    expect(find.text('other.test'), findsOneWidget);
    expect(find.text('github.com'), findsOneWidget);
  });

  testWidgets('leaves no gap when extensions contain no links', (tester) async {
    await showLinks(tester, const TokenOffchainMetadataExtensions());
    expect(tester.getSize(find.byType(MintProjectLinks)).height, 0);
  });

  test('accepts Twitter aliases and restricts branded links to normal HTTPS origins', () {
    const brand = MintProjectLinkBrand.x;
    expect(brand.matches(Uri.parse('https://twitter.com/project')), isTrue);
    for (final url in [
      'http://x.com',
      'ipfs://x.com',
      'https://x.com:444',
      'https://user@x.com',
      'https://notx.com',
    ]) {
      expect(brand.matches(Uri.parse(url)), isFalse, reason: url);
    }
  });
}
