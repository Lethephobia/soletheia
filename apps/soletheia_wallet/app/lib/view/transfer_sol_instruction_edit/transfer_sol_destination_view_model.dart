import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';
import '../../transaction.dart';
import '../../wallet_account.dart';
import 'transfer_sol_destination_view_state.dart';

part 'transfer_sol_destination_view_model.g.dart';

@riverpod
class TransferSolDestinationViewModel
    extends _$TransferSolDestinationViewModel {
  @override
  TransferSolDestinationViewState build(AccountAddress source, String query) {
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
      if (address == source) return false;
      if (input.isEmpty) return true;
      final text = address.toBase58();
      return text != input && text.contains(input);
    }

    return TransferSolDestinationViewState(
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
