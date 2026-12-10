import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/l10n.dart';

import '../support/wallet_account_test_container.dart';

class _AccountReader extends Fake implements AccountReader {
  final accounts = StreamController<Account?>.broadcast();
  int attempts = 0;

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) {
    attempts++;
    return accounts.stream.map(
      (value) => {for (final address in addresses) address: value},
    );
  }
}

void main() {
  testWidgets('ellipsizes a long program name before the title roles', (
    tester,
  ) async {
    const name =
        'Example program with a long descriptive name for transactions';
    const roles = 'Fee payer · Writable';
    final address = AccountAddress(Uint8List(32)..last = 1);
    final reader = _AccountReader();
    addTearDown(reader.accounts.close);
    final container = await walletAccountTestContainer(
      accountReader: (_) => reader,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SizedBox(
              width: 460,
              child: AccountListTile(
                address: address,
                titleSuffix: roles,
                trailing: const Text('#3'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    reader.accounts.add(
      Account.program(
        ProgramAccount.builtin(
          address: address,
          lamports: Lamports(BigInt.one),
          data: AccountData(Uint8List(0)),
          name: ProgramName(name),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final title = find.text(name);
    final suffix = find.text(roles);
    expect(
      tester.renderObject<RenderParagraph>(title).didExceedMaxLines,
      isTrue,
    );
    expect(tester.widget<Text>(title).overflow, TextOverflow.ellipsis);
    expect(
      tester.renderObject<RenderParagraph>(suffix).didExceedMaxLines,
      isFalse,
    );
    expect(
      tester.getTopRight(title).dx,
      lessThan(tester.getTopLeft(suffix).dx),
    );
    expect(
      tester.getTopRight(suffix).dx,
      lessThan(tester.getTopLeft(find.text('#3')).dx),
    );
  });

  testWidgets('replaces only the leading avatar during account retries', (
    tester,
  ) async {
    final reader = _AccountReader();
    addTearDown(reader.accounts.close);
    final address = AccountAddress(Uint8List(32)..last = 1);
    final container = await walletAccountTestContainer(
      accountReader: (_) => reader,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: AccountListTile(address: address)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final progress = find.byType(CircularProgressIndicator);
    final avatar = find.byType(CircleAvatar);
    final subtitle = find.text(address.toBase58());
    final avatarRect = tester.getRect(avatar);
    final addressRect = tester.getRect(subtitle);
    expect(reader.attempts, 1);
    expect(progress, findsNothing);

    final account = Account.system(
      SystemAccount(
        address: address,
        lamports: Lamports(BigInt.one),
        data: AccountData(Uint8List(0)),
      ),
    );
    for (final hasPrevious in [false, true]) {
      reader.accounts.addError(AccountReadFailed(Exception()));
      await tester.pump();
      await tester.pump();
      expect(avatar, findsNothing);
      expect(tester.getCenter(progress), avatarRect.center);
      expect(tester.getRect(subtitle), addressRect);
      expect(
        find.text(hasPrevious ? 'System account' : 'Account'),
        findsOneWidget,
      );
      expect(
        tester.widget<CircularProgressIndicator>(progress).semanticsLabel,
        'Retrying account lookup',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(reader.attempts, hasPrevious ? 3 : 2);
      expect(progress, findsOneWidget);

      reader.accounts.add(account);
      await tester.pumpAndSettle();
      expect(progress, findsNothing);
      expect(tester.getRect(find.byType(AccountAddressAvatar)), avatarRect);
      expect(tester.getRect(subtitle), addressRect);
    }
    // An explicit refresh can carry both the last value and the previous error.
    reader.accounts.addError(AccountReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    expect(progress, findsOneWidget);
    container.invalidate(accountProvider(address.toBase58()));
    await tester.pump();
    await tester.pump();
    expect(progress, findsNothing);
    expect(find.byType(AccountAddressAvatar), findsOneWidget);

    reader.accounts.add(account);
    await tester.pumpAndSettle();
    expect(progress, findsNothing);
    reader.accounts.add(null);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.search_off), findsOneWidget);
    expect(progress, findsNothing);
  });
}
