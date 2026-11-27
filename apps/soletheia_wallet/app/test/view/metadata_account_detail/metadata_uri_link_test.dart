import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/metadata_account_detail/metadata_uri_link.dart';
import 'package:url_launcher_platform_interface/link.dart' show LinkDelegate;
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _Launcher extends UrlLauncherPlatform {
  final supported = {'https', 'http'};
  final opened = <String>[];
  final queried = <String>[];
  bool succeeds = true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async {
    queried.add(url);
    return supported.contains(Uri.parse(url).scheme);
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    expect(options.mode, PreferredLaunchMode.externalApplication);
    opened.add(url);
    return succeeds;
  }
}

void main() {
  late _Launcher launcher;

  setUp(() {
    final original = UrlLauncherPlatform.instance;
    launcher = _Launcher();
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = original);
  });

  Future<void> showLink(WidgetTester tester, String url) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: SelectionArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: MetadataUriLink(Uri.parse(url)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('selects the original URL without launching until tapped', (
    tester,
  ) async {
    const url = 'https://example.test/metadata.json?token=abc';
    await showLink(tester, url);
    final text = find.text(url);
    final style = tester.widget<Text>(text).style!;
    expect(style.decoration, TextDecoration.underline);
    expect(style.color, Theme.of(tester.element(text)).colorScheme.primary);
    final bounds = tester.getRect(text);
    final drag = await tester.startGesture(
      bounds.centerLeft + const Offset(1, 0),
      kind: PointerDeviceKind.mouse,
    );
    await drag.moveTo(bounds.center);
    await drag.moveTo(bounds.centerRight);
    await drag.up();
    await tester.pumpAndSettle();
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );
    expect(paragraph.selections.single.textInside(url), url);
    expect(launcher.opened, isEmpty);
    await tester.tap(text);
    await tester.pumpAndSettle();
    expect(launcher.opened, [url]);
  });

  testWidgets('shows plain URIs unless a supported handler can open them', (
    tester,
  ) async {
    const ipfs = 'ipfs://cid/token.json';
    await showLink(tester, ipfs);
    expect(tester.widget<Text>(find.text(ipfs)).style?.decoration, isNull);
    await tester.longPress(find.text(ipfs));
    await tester.pumpAndSettle();
    expect(launcher.opened, isEmpty);
    const other = 'custom://example/resource';
    await showLink(tester, other);
    expect(tester.widget<Text>(find.text(other)).style?.decoration, isNull);
    expect(launcher.queried, [ipfs]);
    launcher.supported.add('ipfs');
    await showLink(tester, ipfs);
    await tester.tap(find.text(ipfs));
    await tester.pumpAndSettle();
    expect(launcher.opened, [ipfs]);
  });

  testWidgets('reports an external launch failure', (tester) async {
    launcher.succeeds = false;
    const url = 'https://example.test';
    await showLink(tester, url);
    await tester.tap(find.text(url));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(SnackBar, 'Could not open the link.'),
      findsOneWidget,
    );
  });
}
