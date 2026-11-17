import 'dart:async';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

class _Balances implements TokenBalanceReader {
  final events = StreamController<List<MintBalance>>();
  @override
  Stream<List<MintBalance>> watch(AccountAddress owner) => events.stream;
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
    final reader = DefaultTokenHoldingReader(balances, metadata);
    final stream = StreamIterator(reader.watch(owner));
    List<MintBalance> balance(int amount) {
      return [
        if (amount > 0)
          MintBalance(
            mint: mint,
            program: TokenProgram.legacy,
            amount: TokenAmount(BigInt.from(amount)),
            decimals: TokenDecimals(2),
          ),
        if (amount > 0)
          MintBalance(
            mint: secondMint,
            program: TokenProgram.token2022,
            amount: TokenAmount(BigInt.one),
            decimals: TokenDecimals(0),
          ),
      ];
    }

    balances.events.add(balance(1));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current.map((holding) => holding.metadata), [null, null]);
    metadata.streams.single.addError(
      TokenMetadataReadFailed(const FormatException()),
    );
    balances.events.add(balance(2));
    expect(await stream.moveNext(), isTrue);
    final item = TokenMetadata(
      source: TokenMetadataSource.metaplex(address: owner),
      name: const TokenName('Mint'),
      symbol: const TokenSymbol('M'),
    );
    metadata.streams.single.add({secondMint: item});
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, [
      TokenHolding(balance: balance(2).first),
      TokenHolding(balance: balance(2).last, metadata: item),
    ]);
    balances.events.add(balance(0));
    expect(await stream.moveNext(), isTrue);
    expect(stream.current, isEmpty);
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
