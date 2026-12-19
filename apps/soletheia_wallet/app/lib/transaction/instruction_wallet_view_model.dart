import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';
import '../wallet_account.dart';
import 'instruction_wallet_view_state.dart';
import 'recent_transfer_destinations.dart';
import 'transfer_destination_history_repository.dart';

part 'instruction_wallet_view_model.g.dart';

@riverpod
class InstructionWalletViewModel extends _$InstructionWalletViewModel {
  @override
  InstructionWalletViewState build(
    AccountAddress source,
    String query, {
    required bool includeSource,
  }) {
    final cluster = ref.watch(currentClusterProvider).value;
    final history = cluster == null
        ? null
        : ref.watch(recentTransferDestinationsProvider(cluster, source));
    final wallets = ref.watch(walletAccountsProvider);
    final owned = {
      for (final account in wallets.value ?? const []) account.address,
    };
    final input = query.trim();
    bool matches(AccountAddress address) {
      if (!includeSource && address == source) return false;
      if (input.isEmpty) return true;
      final text = address.toBase58();
      return text != input && text.contains(input);
    }

    return InstructionWalletViewState(
      recent: [
        for (final address in history?.value ?? const <AccountAddress>[])
          if (!owned.contains(address) && matches(address)) address,
      ],
      accounts: [
        for (final address in owned)
          if (matches(address)) address,
      ],
      retrying: (history?.retrying ?? false) || wallets.retrying,
    );
  }

  Future<void> remove(AccountAddress destination) {
    return ref
        .read(transferDestinationHistoryRepositoryProvider)
        .remove(
          ref.read(currentClusterProvider).requireValue,
          source: source,
          destination: destination,
        );
  }
}
