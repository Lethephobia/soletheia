import 'dart:async';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

class _Balances implements TokenBalanceReader {
  final events = StreamController<TokenBalances>();
  @override
  Stream<TokenBalances> watch(AccountAddress owner) => events.stream;
}

class _Metadata implements TokenMetadataReader {
  final subscriptions = <Set<MintAccountAddress>>[];
  final streams = <StreamController<Map<MintAccountAddress, TokenMetadata>>>[];
  @override
  Stream<Map<MintAccountAddress, TokenMetadata>> watch(
    Set<MintAccountAddress> mints,
  ) {
    subscriptions.add(mints);
    final controller =
        StreamController<Map<MintAccountAddress, TokenMetadata>>();
    streams.add(controller);
    return controller.stream;
  }
}

void main() {
  test('joins the latest balance, changes watches only for mint changes and cancels both', () async {
    final owner = AccountAddress(Uint8List(32));
    final mint = MintAccountAddress(owner);
    final secondMint = MintAccountAddress(
      AccountAddress(Uint8List(32)..first = 1),
    );
    final balances = _Balances();
    final metadata = _Metadata();
    final reader = DefaultTokenPortfolioReader(balances, metadata);
    final stream = StreamIterator(reader.watch(owner));
    TokenBalances balance(int amount) {
      return TokenBalances(
        lamports: Lamports(BigInt.one),
        tokens: [
          if (amount > 0)
            MintBalance(
              mint: mint,
              amount: TokenAmount(BigInt.from(amount)),
              decimals: TokenDecimals(2),
            ),
          if (amount > 0)
            MintBalance(
              mint: secondMint,
              amount: TokenAmount(BigInt.one),
              decimals: TokenDecimals(0),
            ),
        ],
      );
    }

    balances.events.add(balance(1));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.tokens.map((holding) => holding.metadata), [
      null,
      null,
    ]);
    metadata.streams.single.addError(
      TokenMetadataReadFailed(const FormatException()),
    );
    balances.events.add(balance(2));
    expect(await stream.moveNext(), isTrue);
    const item = TokenMetadata(
      name: TokenName('Mint'),
      symbol: TokenSymbol('M'),
    );
    metadata.streams.single.add({secondMint: item});
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.lamports, balance(2).lamports);
    expect(stream.current.tokens, [
      TokenHolding(balance: balance(2).tokens.first),
      TokenHolding(balance: balance(2).tokens.last, metadata: item),
    ]);
    balances.events.add(balance(0));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.tokens, isEmpty);
    expect(metadata.streams.single.hasListener, isFalse);
    balances.events.add(balance(3));
    expect(await stream.moveNext(), isTrue);
    expect(metadata.subscriptions, [
      {mint, secondMint},
      {mint, secondMint},
    ]);
    await stream.cancel();
    expect(balances.events.hasListener, isFalse);
    expect(metadata.streams.last.hasListener, isFalse);
  });
}
