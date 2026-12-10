import 'dart:convert';

import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/token/token_account_avatar.dart';
import 'package:soletheia/token/token_avatar_view_model.dart';

void main() {
  final uri = TokenImageUri(Uri.https('example.test', '/token.png'));
  final avatar = find.byType(TokenAccountAvatar);
  final wallet = find.byIcon(Icons.account_balance_wallet_outlined);

  testWidgets('marks a loaded mint logo inside the bottom right corner', (
    tester,
  ) async {
    final logo = MemoryImage(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
        '/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==',
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenAvatarViewModelProvider.overrideWith((ref, _) => logo),
        ],
        child: MaterialApp(
          home: Center(child: TokenAccountAvatar(image: uri)),
        ),
      ),
    );
    await tester.runAsync(() => precacheImage(logo, tester.element(avatar)));
    await tester.pumpAndSettle();
    final mark = find.ancestor(of: wallet, matching: find.byType(CircleAvatar));
    expect(tester.getSize(avatar), const Size.square(36));
    expect(tester.getSize(mark), const Size.square(16));
    expect(tester.getBottomRight(mark), tester.getBottomRight(avatar));
    expect(tester.widget<Icon>(wallet).size, 12);
    final colors = Theme.of(tester.element(avatar)).colorScheme;
    expect(
      tester.widget<CircleAvatar>(mark).backgroundColor,
      colors.secondaryContainer,
    );
  });

  testWidgets('uses the plain wallet for absent and unavailable images', (
    tester,
  ) async {
    for (final image in [null, uri]) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Center(child: TokenAccountAvatar(image: image)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(wallet, findsOneWidget);
      expect(tester.getSize(find.byType(CircleAvatar)), const Size.square(36));
      expect(find.byType(RawImage), findsNothing);
    }
  });
}
