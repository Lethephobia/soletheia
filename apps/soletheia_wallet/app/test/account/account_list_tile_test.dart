import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/token.dart' show TokenAccountAvatar, TokenAvatar;

import '../support/test_chain_accounts.dart';
import '../support/test_mint_account_reader.dart';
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

class _Registry implements TokenRegistry {
  final requests = <Set<MintAccountAddress>>[];
  final entries = <MintAccountAddress, TokenRegistryEntry>{};

  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    requests.add(mints);
    return entries;
  }
}

void main() {
  testWidgets('batches mint names and logos and keeps addresses and roles', (
    tester,
  ) async {
    MintAccount mint(int id) {
      return MintAccount(
        address: MintAccountAddress(AccountAddress(Uint8List(32)..last = id)),
        lamports: Lamports(BigInt.one),
        data: AccountData(Uint8List(0)),
        program: TokenProgram.original,
        decimals: TokenDecimals(6),
        supply: TokenAmount(BigInt.one),
      );
    }

    final first = mint(1);
    final second = mint(2);
    final token = TokenAccount(
      address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = 3)),
      lamports: Lamports(BigInt.one),
      data: AccountData(Uint8List(0)),
      owner: AccountAddress(Uint8List(32)..last = 4),
      program: first.program,
      mint: first.address,
      amount: TokenAmount(BigInt.one),
      delegatedAmount: TokenAmount(BigInt.zero),
      isAssociated: false,
    );
    final chain = TestChainAccounts([]);
    chain.accounts[token.address.value] = Account.data(
      DataAccount.token(token),
    );
    for (final account in [first, second]) {
      chain.accounts[account.address.value] = Account.data(
        DataAccount.mint(account),
      );
    }
    final batches = <Set<MintAccountAddress>>[];
    final updates =
        StreamController<Map<MintAccountAddress, MintAccount>>.broadcast();
    addTearDown(updates.close);
    final registry = _Registry();
    final image = TokenImageUri(Uri.https('example.test', '/token.png'));
    registry.entries[first.address] = TokenRegistryEntry(
      name: const TokenName('Registry name'),
      symbol: const TokenSymbol('REG'),
      image: image,
    );
    final container = await walletAccountTestContainer(
      accountReader: (_) => chain,
      mintReader: TestMintAccountReader((addresses) {
        batches.add(addresses);
        return updates.stream;
      }),
      tokenRegistry: registry,
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Column(
              children: [
                AccountListTile(
                  address: first.address.value,
                  titleSuffix: const Text('Writable'),
                  trailing: const Text('#3'),
                ),
                AccountListTile(address: second.address.value),
                AccountListTile(address: first.address.value),
                AccountListTile(address: token.address.value),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mint account'), findsNWidgets(3));
    final tokenAvatar = find.byType(TokenAccountAvatar);
    expect(tester.widget<TokenAccountAvatar>(tokenAvatar).owner, token.owner);
    expect(tester.widget<TokenAccountAvatar>(tokenAvatar).info.image, isNull);
    final keys = {first.address, second.address};
    expect(batches, [keys]);
    final metadata = TokenMetadata(
      name: const TokenName('USD Coin'),
      symbol: const TokenSymbol('USDC'),
      source: TokenMetadataSource.metaplex(
        address: second.address.value,
        owner: first.address.value,
      ),
    );
    final enriched = first.copyWith(metadata: metadata);
    final symbolOnly = second.copyWith(
      metadata: metadata.copyWith(
        name: const TokenName(' '),
        symbol: const TokenSymbol('EX'),
      ),
    );
    updates.add({first.address: enriched, second.address: symbolOnly});
    await tester.pumpAndSettle();
    expect(find.text('USD Coin'), findsNWidgets(2));
    expect(find.text('Registry name'), findsNothing);
    expect(find.text('EX'), findsOneWidget);
    expect(find.text(first.address.value.toBase58()), findsNWidgets(2));
    expect(find.text('Writable'), findsOneWidget);
    expect(find.text('#3'), findsOneWidget);
    final avatars = tester.widgetList<TokenAvatar>(find.byType(TokenAvatar));
    expect(avatars.map((avatar) => avatar.info.image), [
      image,
      null,
      image,
      image,
    ]);
    expect(avatars.first.info.symbol, metadata.symbol);
    expect(
      tester.widget<TokenAccountAvatar>(tokenAvatar).info,
      avatars.first.info,
    );
    expect(find.text('Token account'), findsOneWidget);
    expect(find.text(token.address.value.toBase58()), findsOneWidget);
    updates.add({
      first.address: enriched.copyWith(supply: TokenAmount(BigInt.two)),
      second.address: symbolOnly,
    });
    await tester.pumpAndSettle();
    expect(registry.requests, [keys]);
    expect(batches, [keys]);
    updates.add({first.address: first, second.address: second});
    await tester.pumpAndSettle();
    expect(find.text('Registry name'), findsNWidgets(2));
    expect(find.text('Mint account'), findsOneWidget);
    expect(find.byIcon(Icons.token_outlined), findsOneWidget);
  });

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
                titleSuffix: const Text(roles),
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

  testWidgets('shows retry progress only before the first account result', (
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
    reader.accounts.addError(AccountReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    expect(avatar, findsNothing);
    expect(tester.getCenter(progress), avatarRect.center);
    expect(tester.getRect(subtitle), addressRect);
    expect(find.text('Account'), findsOneWidget);
    expect(
      tester.widget<CircularProgressIndicator>(progress).semanticsLabel,
      'Retrying account lookup',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(reader.attempts, 2);
    expect(progress, findsOneWidget);

    reader.accounts.add(account);
    await tester.pumpAndSettle();
    expect(progress, findsNothing);
    expect(tester.getRect(find.byType(AccountAddressAvatar)), avatarRect);
    expect(tester.getRect(subtitle), addressRect);

    reader.accounts.addError(AccountReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    expect(progress, findsNothing);
    expect(find.text('System account'), findsOneWidget);
    expect(tester.getRect(find.byType(AccountAddressAvatar)), avatarRect);
    await tester.pump(const Duration(seconds: 1));
    expect(reader.attempts, 3);
    expect(progress, findsNothing);
    expect(find.byType(AccountAddressAvatar), findsOneWidget);

    // An explicit refresh can carry both the last value and the previous error.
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

    reader.accounts.addError(AccountReadFailed(Exception()));
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.search_off), findsOneWidget);
    expect(progress, findsNothing);
    reader.accounts.add(account);
    await tester.pumpAndSettle();
    expect(find.byType(AccountAddressAvatar), findsOneWidget);
  });
}
