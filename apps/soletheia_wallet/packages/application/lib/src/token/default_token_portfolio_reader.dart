import 'dart:async';

import '../account/account_address.dart';
import 'mint_account_address.dart';
import 'token_balance_reader.dart';
import 'token_balances.dart';
import 'token_holding.dart';
import 'token_metadata.dart';
import 'token_metadata_reader.dart';
import 'token_metadata_reader_exception.dart';
import 'token_portfolio.dart';
import 'token_portfolio_reader.dart';

class DefaultTokenPortfolioReader implements TokenPortfolioReader {
  const DefaultTokenPortfolioReader(this.balanceReader, this.metadataReader);

  final TokenBalanceReader balanceReader;
  final TokenMetadataReader metadataReader;

  @override
  Stream<TokenPortfolio> watch(AccountAddress owner) {
    late StreamController<TokenPortfolio> controller;
    late StreamSubscription<TokenBalances> balancesSubscription;
    StreamSubscription<Map<MintAccountAddress, TokenMetadata>>?
    metadataSubscription;
    late TokenBalances balances;
    var mints = <MintAccountAddress>{};
    var metadata = <MintAccountAddress, TokenMetadata>{};

    void emit() {
      controller.add(
        TokenPortfolio(
          lamports: balances.lamports,
          tokens: [
            for (final balance in balances.tokens)
              TokenHolding(balance: balance, metadata: metadata[balance.mint]),
          ],
        ),
      );
    }

    void onBalances(TokenBalances value) {
      balances = value;
      final next = {for (final token in value.tokens) token.mint};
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
