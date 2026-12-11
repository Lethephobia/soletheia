import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart' show AccountAddressAvatar;
import 'package:soletheia/token.dart' show TokenAccountAvatar, TokenAvatar;
import 'package:soletheia/token/token_avatar_view_model.dart';

void main() {
  final owner = AccountAddress(Uint8List(32)..last = 42);
  final uri = TokenImageUri(Uri.https('example.test', '/token.png'));
  final avatar = find.byType(TokenAccountAvatar);
  final ownerAvatar = find.byType(AccountAddressAvatar);
  final mintAvatar = find.byType(TokenAvatar);

  Future<void> pumpAvatar(
    WidgetTester tester,
    TokenDisplayInfo info, {
    ImageProvider? logo,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenAvatarViewModelProvider.overrideWith((ref, _) => logo),
        ],
        child: MaterialApp(
          home: Center(
            child: TokenAccountAvatar(owner: owner, info: info),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('overlaps the owner and mint within a single avatar slot', (
    tester,
  ) async {
    final logo = MemoryImage(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
        '/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==',
      ),
    );
    await pumpAvatar(tester, TokenDisplayInfo(image: uri), logo: logo);
    final bounds = tester.getRect(avatar);
    expect(bounds.size, const Size.square(36));
    expect(tester.widget<AccountAddressAvatar>(ownerAvatar).address, owner);
    expect(tester.getRect(ownerAvatar), bounds.topLeft & const Size.square(30));
    final mint = tester.getRect(mintAvatar);
    expect(mint.size, const Size.square(20));
    expect(mint.bottomRight, bounds.bottomRight);
    final circle = find.descendant(
      of: mintAvatar,
      matching: find.byType(CircleAvatar),
    );
    expect(tester.widget<CircleAvatar>(circle).foregroundImage, logo);
    final ring = find.ancestor(
      of: mintAvatar,
      matching: find.byType(Container),
    );
    final decoration =
        tester.widget<Container>(ring).decoration! as BoxDecoration;
    final border = decoration.border! as Border;
    expect(border.top.width, 2);
    expect(
      border.top.color,
      Theme.of(tester.element(avatar)).colorScheme.surfaceContainerLow,
    );
  });

  testWidgets('keeps the owner when the mint logo is unavailable', (
    tester,
  ) async {
    await pumpAvatar(
      tester,
      TokenDisplayInfo(image: uri, symbol: const TokenSymbol('USDC')),
    );
    expect(find.text('U'), findsOneWidget);
    expect(tester.widget<AccountAddressAvatar>(ownerAvatar).address, owner);
    await pumpAvatar(tester, const TokenDisplayInfo());
    expect(find.byIcon(Icons.token_outlined), findsOneWidget);
    expect(tester.getSize(avatar), const Size.square(36));
    expect(tester.getRect(mintAvatar).size, const Size.square(20));
  });
}
