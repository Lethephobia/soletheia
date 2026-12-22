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
    TokenDisplayInfo? token,
    ImageProvider? image,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenAvatarViewModelProvider.overrideWith((ref, _) => image),
        ],
        child: MaterialApp(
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
    expect(
      tester.widget<QrImageView>(qr).errorCorrectionLevel,
      QrErrorCorrectLevel.H,
    );
    expect(tester.getSize(qr), const Size.square(240));
  }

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
