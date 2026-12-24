import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/token/token_avatar_view_model.dart';
import 'package:soletheia/view/receive/receive_qr_code.dart';

void main() {
  final uri = TokenImageUri(Uri.https('example.test', '/token.png'));
  final qr = find.byType(QrImageView);

  Future<void> pumpCode(
    WidgetTester tester, {
    ThemeData? theme,
    TokenDisplayInfo? token,
    ImageProvider? image,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenAvatarViewModelProvider.overrideWith((ref, _) => image),
        ],
        child: MaterialApp(
          theme: theme,
          home: Center(
            child: ReceiveQrCode(
              address: '1' * 32,
              token: token,
              semanticsLabel: 'QR code',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final code = tester.widget<QrImageView>(qr);
    expect(code.errorCorrectionLevel, QrErrorCorrectLevel.H);
    expect(tester.getSize(qr), const Size.square(240));
  }

  testWidgets('uses light QR modules on the lowest dark surface', (
    tester,
  ) async {
    final theme = ThemeData.dark();
    await pumpCode(tester, theme: theme);
    final code = tester.widget<QrImageView>(qr);
    expect(code.backgroundColor, theme.colorScheme.surfaceContainerLowest);
    expect(code.eyeStyle.color, theme.colorScheme.primaryFixed);
    expect(code.dataModuleStyle.color, theme.colorScheme.primaryFixed);
  });

  testWidgets('uses dark QR modules on the lowest light surface', (
    tester,
  ) async {
    final theme = ThemeData.light();
    await pumpCode(tester, theme: theme);
    final code = tester.widget<QrImageView>(qr);
    expect(code.backgroundColor, theme.colorScheme.surfaceContainerLowest);
    expect(code.eyeStyle.color, theme.colorScheme.onPrimaryFixed);
    expect(code.dataModuleStyle.color, theme.colorScheme.onPrimaryFixed);
  });

  testWidgets('centers the Solana logo on a wallet QR code', (tester) async {
    await pumpCode(tester);
    expect(tester.getCenter(find.byType(SolAvatar)), tester.getCenter(qr));
  });

  testWidgets('centers the mint image without showing Solana underneath', (
    tester,
  ) async {
    const image = AssetImage('assets/project_links/github_black.png');
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.runAsync(
      () => precacheImage(image, tester.element(find.byType(SizedBox).last)),
    );
    await pumpCode(
      tester,
      token: TokenDisplayInfo(image: uri),
      image: image,
    );
    final logo = find.image(image);
    expect(tester.getCenter(logo), tester.getCenter(qr));
    expect(tester.getSize(logo), const Size.square(36));
    expect(find.byType(SolAvatar), findsNothing);
  });

  testWidgets('uses Solana while the mint image is unavailable', (
    tester,
  ) async {
    await pumpCode(
      tester,
      token: TokenDisplayInfo(image: uri, symbol: const TokenSymbol('EX')),
    );
    expect(find.byType(SolAvatar), findsOneWidget);
    expect(find.text('E'), findsNothing);
  });
}
