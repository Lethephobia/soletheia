import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/token/metadata_uri_link.dart';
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

  Future<void> showLink(
    WidgetTester tester,
    String url, {
    bool button = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: button
                ? MetadataUriLink.button(
                    Uri.parse(url),
                    label: 'Website',
                    icon: const Icon(Icons.language),
                  )
                : MetadataUriLink(Uri.parse(url)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('keeps the URL unselectable and opens it only on tap', (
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
    expect(paragraph.selections, isEmpty);
    expect(launcher.opened, isEmpty);
    await tester.tap(text);
    await tester.pumpAndSettle();
    expect(launcher.opened, [url]);
  });

  testWidgets('fits the rounded highlight to each wrapped line', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    const url = 'https://example.test/metadata/1234567890.json';
    await showLink(tester, url);

    final text = find.text(url);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );
    final lines = paragraph.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: url.length),
    );
    expect(lines.length, greaterThan(1));
    final highlight = find
        .descendant(
          of: find.byType(MetadataUriLink),
          matching: find.byType(ClipPath),
        )
        .first;
    final bounds = tester.getRect(highlight);
    final textBounds = tester.getRect(text);
    expect(textBounds.left - bounds.left, 4);
    expect(bounds.right - textBounds.right, 4);
    expect(bounds.bottom - textBounds.bottom, 2);

    final lastLine = lines.last.toRect().shift(
      textBounds.topLeft - bounds.topLeft,
    );
    final trailing = Offset(bounds.width - 1, lastLine.center.dy);
    expect(trailing.dx, greaterThan(lastLine.right + 4));
    final clip = tester
        .widget<ClipPath>(highlight)
        .clipper!
        .getClip(bounds.size);
    expect(clip.contains(Offset(0.5, bounds.height - 0.5)), isFalse);
    expect(clip.contains(lastLine.centerLeft - const Offset(3, 0)), isTrue);
    expect(clip.contains(lastLine.centerRight + const Offset(3, 0)), isTrue);
    expect(clip.contains(lastLine.centerRight + const Offset(5, 0)), isFalse);
    expect(
      clip.contains(Offset(lastLine.center.dx, bounds.height - 1)),
      isTrue,
    );
    expect(clip.contains(trailing), isFalse);
    await tester.tapAt(bounds.topLeft + trailing);
    await tester.pumpAndSettle();
    expect(launcher.opened, isEmpty);
    await tester.tapAt(bounds.topLeft + lastLine.center);
    await tester.pumpAndSettle();
    expect(launcher.opened, [url]);
  });

  testWidgets('shows plain URIs unless a supported handler can open them', (
    tester,
  ) async {
    const ipfs = 'ipfs://cid/token.json';
    await showLink(tester, ipfs);
    expect(tester.widget<Text>(find.text(ipfs)).style?.decoration, isNull);
    await tester.tap(find.text(ipfs));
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

  group('Copy URL', () {
    const url = 'https://example.test/file.json?token=a%20b&lang=en#info';
    final copied = <String>[];
    var failCopy = false;

    setUp(() {
      copied.clear();
      failCopy = false;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          if (failCopy) throw PlatformException(code: 'unavailable');
          copied.add(call.arguments['text'] as String);
        }
        return null;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(SystemChannels.platform, null);
      });
    });

    testWidgets(
      'project buttons open on tap and copy on secondary click or long press',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        tester.view.physicalSize = const Size(1000, 800);
        await showLink(tester, url, button: true);
        final button = find.text('Website');
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(launcher.opened, [url]);
        await tester.tap(
          button,
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryMouseButton,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(MenuItemButton, 'Copy URL'));
        await tester.pumpAndSettle();
        expect(copied, [url]);
        tester.view.physicalSize = const Size(390, 844);
        await tester.pumpAndSettle();
        await tester.longPress(button);
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        await tester.tap(find.widgetWithText(ListTile, 'Copy URL'));
        await tester.pumpAndSettle();
        expect(copied, [url, url]);
        expect(launcher.opened, [url]);
      },
    );

    testWidgets('opens at the secondary click and copies the complete URL', (
      tester,
    ) async {
      await showLink(tester, url);
      final position = tester.getTopLeft(find.text(url)) + const Offset(32, 10);
      await tester.tapAt(
        position,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      final action = find.widgetWithText(MenuItemButton, 'Copy URL');
      expect(tester.getTopLeft(action).dx, closeTo(position.dx, 1));
      expect(copied, isEmpty);
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(action, findsNothing);
      expect(copied, [url]);
      expect(launcher.opened, isEmpty);
      expect(find.widgetWithText(SnackBar, 'URL copied.'), findsOneWidget);
    });

    testWidgets('uses a bottom sheet for a compact long press', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await showLink(tester, url);
      await tester.longPressAt(
        tester.getTopLeft(find.text(url)) + const Offset(16, 10),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(copied, isEmpty);
      await tester.tap(find.widgetWithText(ListTile, 'Copy URL'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(copied, [url]);
      expect(launcher.opened, isEmpty);
    });

    testWidgets('allows copying a URI without a system handler', (
      tester,
    ) async {
      const ipfs = 'ipfs://cid/token.json';
      await showLink(tester, ipfs);
      await tester.longPress(find.text(ipfs));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'Copy URL'));
      await tester.pumpAndSettle();
      expect(copied, [ipfs]);
      expect(launcher.opened, isEmpty);
    });

    testWidgets('reports clipboard failure without opening the URL', (
      tester,
    ) async {
      failCopy = true;
      await showLink(tester, url);
      await tester.longPress(find.text(url));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy URL'));
      await tester.pumpAndSettle();
      expect(copied, isEmpty);
      expect(launcher.opened, isEmpty);
      expect(
        find.widgetWithText(SnackBar, 'Could not copy the URL.'),
        findsOneWidget,
      );
    });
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
