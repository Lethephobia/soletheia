import 'dart:async';

import '../account/account_address.dart';
import 'mint_account_address.dart';
import 'mint_balance.dart';
import 'token_balance_reader.dart';
import 'token_holding.dart';
import 'token_holding_reader.dart';
import 'token_metadata.dart';
import 'token_metadata_reader.dart';
import 'token_metadata_reader_exception.dart';

class DefaultTokenHoldingReader implements TokenHoldingReader {
  const DefaultTokenHoldingReader(this.balanceReader, this.metadataReader);

  final TokenBalanceReader balanceReader;
  final TokenMetadataReader metadataReader;

  @override
  Stream<List<TokenHolding>> watch(AccountAddress owner) {
    late StreamController<List<TokenHolding>> controller;
    late StreamSubscription<List<MintBalance>> balancesSubscription;
    StreamSubscription<Map<MintAccountAddress, TokenMetadata>>?
    metadataSubscription;
    late List<MintBalance> balances;
    var mints = <MintAccountAddress>{};
    var metadata = <MintAccountAddress, TokenMetadata>{};

    void emit() {
      controller.add([
        for (final balance in balances)
          TokenHolding(balance: balance, metadata: metadata[balance.mint]),
      ]);
    }

    void onBalances(List<MintBalance> value) {
      balances = value;
      final next = {for (final token in value) token.mint};
      final changed = next.length != mints.length || !mints.containsAll(next);
      metadata.removeWhere((mint, _) => !next.contains(mint));
      emit();
      if (!changed) return;
      mints = next;
      unawaited(metadataSubscription?.cancel());
      metadataSubscription = null;
      if (next.isEmpty) return;
      metadataSubscription = metadataReader
          .watch(Set.unmodifiable(next))
          .listen(
            (snapshot) {
              if (!identical(mints, next)) return;
              metadata = Map.of(snapshot);
              emit();
            },
            onError: (Object error, StackTrace stack) {
              // Metadata is optional. Keep the last snapshot while the reader retries.
              if (error is! TokenMetadataReaderException) {
                controller.addError(error, stack);
              }
            },
          );
    }

    controller = StreamController(
      onListen: () {
        balancesSubscription = balanceReader
            .watch(owner)
            .listen(
              onBalances,
              onError: controller.addError,
              onDone: () async {
                await metadataSubscription?.cancel();
                await controller.close();
              },
            );
      },
      onCancel: () async {
        await Future.wait([
          balancesSubscription.cancel(),
          if (metadataSubscription case final sub?) sub.cancel(),
        ]);
      },
    );
    return controller.stream;
  }
}
