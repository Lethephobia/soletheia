import 'dart:async';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

class _Accounts implements TokenAccountReader {
  final events = StreamController<List<TokenAccount>>();
  @override
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner) =>
      events.stream;
}

class _Mints implements MintAccountReader {
  final subscriptions = <Set<MintAccountAddress>>[];
  final streams = <StreamController<Map<MintAccountAddress, MintAccount>>>[];
  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) {
    subscriptions.add(mints);
    final controller = StreamController<Map<MintAccountAddress, MintAccount>>();
    streams.add(controller);
    return controller.stream;
  }
}

void main() {
  test('pages complete mints, skips NFTs, ignores stale cursors and keeps earlier watches', () async {
    final owner = AccountAddress(Uint8List(32));
    final accounts = _Accounts();
    final mints = _Mints();
    final requests = StreamController<FungibleTokenHoldingRequest>();
    final windows = <FungibleTokenHoldingWindow>[];
    final subscription = DefaultFungibleTokenHoldingReader(
      accounts,
      mints,
    ).watchByOwner(owner, requests: requests.stream).listen(windows.add);
    addTearDown(subscription.cancel);
    final tokens = [
      for (var index = 1; index <= 64; index++)
        TokenAccount(
          lamports: Lamports(BigInt.zero),
          data: AccountData(Uint8List(0)),
          program: TokenProgram.original,
          owner: owner,
          delegatedAmount: TokenAmount(BigInt.zero),
          isAssociated: false,
          address: TokenAccountAddress(
            AccountAddress(Uint8List(32)..last = index),
          ),
          mint: MintAccountAddress(AccountAddress(Uint8List(32)..last = index)),
          amount: TokenAmount(BigInt.zero),
        ),
    ];
    accounts.events.add([
      ...tokens,
      tokens.first.copyWith(address: TokenAccountAddress(owner)),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(
      mints.subscriptions.single,
      tokens.take(20).map((t) => t.mint).toSet(),
    );

    Future<void> resolve({bool nft = false}) async {
      mints.streams.last.add({
        for (final key in mints.subscriptions.last)
          key: MintAccount(
            address: key,
            data: AccountData(Uint8List(0)),
            lamports: Lamports(BigInt.zero),
            decimals: TokenDecimals(0),
            program: TokenProgram.original,
            supply: TokenAmount(BigInt.one),
            isMetaplexNft: nft,
          ),
      });
      await Future<void>.delayed(Duration.zero);
    }

    await resolve(nft: true);
    expect(windows, isEmpty);
    expect(
      mints.subscriptions.last,
      tokens.skip(20).take(20).map((t) => t.mint).toSet(),
    );
    await resolve();
    expect(windows.last.entries, hasLength(20));
    final cursor = windows.last.nextCursor!;
    requests.add(FungibleTokenHoldingRequest.after(cursor));
    requests.add(FungibleTokenHoldingRequest.after(cursor));
    await Future<void>.delayed(Duration.zero);
    expect(windows.last.isLoadingMore, isTrue);
    expect(windows.last.entries, hasLength(20));
    expect(mints.subscriptions, hasLength(3));
    await resolve();
    expect(windows.last.entries, hasLength(40));
    expect(mints.streams.every((s) => s.hasListener), isTrue);
    final previous = windows.last;
    requests.add(FungibleTokenHoldingRequest.include(tokens.last.mint));
    await Future<void>.delayed(Duration.zero);
    expect(mints.subscriptions.last, {tokens.last.mint});
    await resolve();
    expect(windows.last.entries.last.mintAccount.address, tokens.last.mint);
    expect(windows.last.nextCursor, previous.nextCursor);
    requests.add(FungibleTokenHoldingRequest.after(windows.last.nextCursor!));
    await Future<void>.delayed(Duration.zero);
    await resolve();
    expect(windows.last.entries, hasLength(44));
    expect(windows.last.nextCursor, isNull);
    await subscription.cancel();
    expect(mints.streams.any((s) => s.hasListener), isFalse);
    expect(requests.hasListener, isFalse);
    expect(accounts.events.hasListener, isFalse);

    final restarted = _Accounts();
    final retry = DefaultFungibleTokenHoldingReader(restarted, mints)
        .watchByOwner(owner, requests: const Stream.empty(), previous: previous)
        .first;
    restarted.events.add(tokens);
    await Future<void>.delayed(Duration.zero);
    await resolve();
    await resolve();
    expect((await retry).entries, hasLength(40));
  });

  test('joins the latest token accounts, changes watches only for mint changes and cancels both', () async {
    final owner = AccountAddress(Uint8List(32));
    final mint = MintAccountAddress(owner);
    final secondMint = MintAccountAddress(
      AccountAddress(Uint8List(32)..first = 1),
    );
    final accounts = _Accounts();
    final mints = _Mints();
    final reader = DefaultFungibleTokenHoldingReader(accounts, mints);
    final stream = StreamIterator(
      reader.watchByOwner(owner).map((window) => window.entries),
    );
    addTearDown(stream.cancel);
    final first = TokenAccount(
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      program: TokenProgram.original,
      owner: owner,
      delegatedAmount: TokenAmount(BigInt.zero),
      isAssociated: false,
      address: TokenAccountAddress(owner),
      mint: mint,
      amount: TokenAmount(BigInt.from(3)),
    );
    final second = first.copyWith(
      address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = 1)),
      amount: TokenAmount(BigInt.from(4)),
    );
    final empty = first.copyWith(
      address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = 2)),
      mint: secondMint,
      amount: TokenAmount(BigInt.zero),
    );
    accounts.events.add([first, empty, second]);
    final firstEmission = stream.moveNext();
    await Future<void>.delayed(Duration.zero);
    final info = MintAccount(
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      address: mint,
      program: TokenProgram.original,
      decimals: TokenDecimals(6),
      supply: TokenAmount(BigInt.zero),
    );
    final other = info.copyWith(address: secondMint);
    mints.streams.single.add({mint: info, secondMint: other});
    expect(await firstEmission, isTrue);
    expect(stream.current.first.accounts, [first, second]);
    expect(stream.current.first.totalAmount, TokenAmount(BigInt.from(7)));
    expect(stream.current.last.accounts, [empty]);
    expect(stream.current.last.mintAccount, other);
    expect(stream.current.first.mintAccount, info);
    final nativeNft = other.copyWith(
      program: TokenProgram.token2022,
      extensions: const [MintExtension.known(MintExtensionType.tokenMetadata)],
      decimals: TokenDecimals(0),
      supply: TokenAmount(BigInt.one),
    );
    mints.streams.single.add({
      mint: info.copyWith(isMetaplexNft: true),
      secondMint: nativeNft,
    });
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);
    mints.streams.single.add({mint: info, secondMint: other});
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.last.accounts, [empty]);
    final consolidated = first.copyWith(amount: TokenAmount(BigInt.from(7)));
    accounts.events.add([consolidated, empty]);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.first.accounts, [consolidated]);
    expect(stream.current.first.mintAccount, info);
    expect(mints.subscriptions, [
      {mint, secondMint},
    ]);

    accounts.events.add([empty]);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.single.accounts, [empty]);
    expect(mints.streams.first.hasListener, isFalse);
    expect(mints.subscriptions.last, {secondMint});
    accounts.events.add([]);
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);
    expect(mints.streams.last.hasListener, isFalse);
    await stream.cancel();
    expect(accounts.events.hasListener, isFalse);
  });
}
