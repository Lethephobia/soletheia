import 'package:application/account.dart' show AccountAddress;
import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:application/token.dart'
    show MintAccountAddress, TokenAccountAddress;
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../l10n.dart';
import '../network/current_cluster.dart';
import '../responsive.dart';
import '../shell/account_tokens.dart';
import '../shell/account_transactions.dart';
import '../shell/program_idl_reference.dart';
import '../shell/token_list.dart';
import '../shell/wallet_account.dart';
import '../shell/wallet_account_list.dart';
import '../view/account_detail.dart';
import '../view/burn_checked_instruction_edit.dart';
import '../view/close_account_instruction_edit.dart';
import '../view/cluster_switch.dart';
import '../view/create_idempotent_instruction_edit.dart';
import '../view/memo_instruction_edit.dart';
import '../view/mnemonic_wallet_account_creation.dart';
import '../view/mnemonic_wallet_account_derivation.dart';
import '../view/mnemonic_wallet_account_import.dart';
import '../view/mnemonic_wallet_account_list.dart';
import '../view/mpl_core_transfer_v1_instruction_edit.dart';
import '../view/nft_detail.dart';
import '../view/nft_send.dart';
import '../view/onboarding.dart';
import '../view/private_key_wallet_account_import.dart';
import '../view/private_key_wallet_account_list.dart';
import '../view/program_idl_detail.dart';
import '../view/program_idl_reference.dart';
import '../view/receive.dart';
import '../view/rpc_endpoint_edit.dart';
import '../view/rpc_endpoints.dart';
import '../view/scan.dart';
import '../view/settings.dart';
import '../view/swap.dart';
import '../view/token_holding_detail.dart';
import '../view/token_list.dart';
import '../view/transaction_config_edit.dart';
import '../view/transaction_creation.dart';
import '../view/transaction_detail.dart';
import '../view/transaction_history.dart';
import '../view/transaction_instruction_detail.dart';
import '../view/transaction_logs.dart';
import '../view/transaction_review.dart';
import '../view/transfer_checked_instruction_edit.dart';
import '../view/transfer_sol_instruction_edit.dart';
import '../view/vanity_search.dart';
import '../view/wallet_account_list.dart';
import '../wallet_account.dart';
import '../wallet_account/wallet_account_menu_button.dart';

part 'account_tokens/account_nft_detail_route.dart';
part 'account_tokens/account_token_holding_detail_route.dart';
part 'account_tokens/account_tokens_route.dart';
part 'account_tokens/account_tokens_shell_route.dart';
part 'account_transactions/account_transaction_detail_route.dart';
part 'account_transactions/account_transaction_instruction_route.dart';
part 'account_transactions/account_transactions_route.dart';
part 'account_transactions/account_transactions_shell_route.dart';
part 'program_idl_reference/program_idl_entry_route.dart';
part 'program_idl_reference/program_idl_json_route.dart';
part 'program_idl_reference/program_idl_overview_route.dart';
part 'program_idl_reference/program_idl_reference_route.dart';
part 'program_idl_reference/program_idl_reference_shell_route.dart';
part 'root/add_wallet_account_route.dart';
part 'root/burn_checked_instruction_edit_route.dart';
part 'root/close_account_instruction_edit_route.dart';
part 'root/cluster_switch_route.dart';
part 'root/create_idempotent_instruction_edit_route.dart';
part 'root/licenses_route.dart';
part 'root/memo_instruction_edit_route.dart';
part 'root/mnemonic_wallet_account_creation_route.dart';
part 'root/mnemonic_wallet_account_derivation_route.dart';
part 'root/mnemonic_wallet_account_import_route.dart';
part 'root/mpl_core_transfer_v1_instruction_edit_route.dart';
part 'root/onboarding_route.dart';
part 'root/private_key_wallet_account_import_route.dart';
part 'root/receive_route.dart';
part 'root/rpc_endpoint_edit_route.dart';
part 'root/scan_route.dart';
part 'root/transaction_config_edit_route.dart';
part 'root/transaction_config_field.dart';
part 'root/transaction_creation_route.dart';
part 'root/transaction_review_route.dart';
part 'root/transfer_checked_instruction_edit_route.dart';
part 'root/transfer_sol_instruction_edit_route.dart';
part 'router.g.dart';
part 'settings/rpc_endpoints_route.dart';
part 'settings/settings_route.dart';
part 'settings/settings_shell_route.dart';
part 'token_list/account_detail_route.dart';
part 'token_list/linked_account_detail_route.dart';
part 'token_list/nft_detail_route.dart';
part 'token_list/nft_send_route.dart';
part 'token_list/token_holding_detail_route.dart';
part 'token_list/token_list_route.dart';
part 'token_list/token_list_shell_route.dart';
part 'token_list/token_account_close_route.dart';
part 'token_list/token_burn_route.dart';
part 'token_list/token_send_route.dart';
part 'transaction_history/transaction_detail_route.dart';
part 'transaction_history/transaction_history_route.dart';
part 'transaction_history/transaction_history_shell_route.dart';
part 'transaction_history/transaction_instruction_detail_route.dart';
part 'transaction_history/transaction_instruction_idl_route.dart';
part 'transaction_history/transaction_logs_route.dart';
part 'wallet_account/token_branch.dart';
part 'wallet_account/trade_branch.dart';
part 'wallet_account/trade_route.dart';
part 'wallet_account/transaction_history_branch.dart';
part 'wallet_account/wallet_account_shell_route.dart';
part 'token_list/linked_account_shell_route.dart';
part 'wallet_account_list/mnemonic_wallet_account_list_route.dart';
part 'wallet_account_list/private_key_wallet_account_list_route.dart';
part 'wallet_account_list/vanity_search_route.dart';
part 'wallet_account_list/wallet_account_list_route.dart';
part 'wallet_account_list/wallet_account_list_shell_route.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final initiallyHasWalletAccounts = ref
      .read(walletAccountsProvider)
      .requireValue
      .isNotEmpty;
  final tokens = const TokenListRoute().location;

  String? redirect(BuildContext context, GoRouterState state) {
    final selection = ref.read(currentWalletAccountAddressProvider);
    final hasWalletAccounts = selection.hasValue
        ? selection.value != null
        : initiallyHasWalletAccounts;
    final onboarding = OnboardingRoute.contains(state.uri);
    if (!hasWalletAccounts && !onboarding) {
      return const OnboardingRoute().location;
    }
    if (hasWalletAccounts && onboarding) return tokens;
    return null;
  }

  RoutingConfig routes() {
    return RoutingConfig(routes: $appRoutes, redirect: redirect);
  }

  final config = ValueNotifier(routes());
  final router = GoRouter.routingConfig(
    routingConfig: config,
    navigatorKey: _rootNavigatorKey,
    initialLocation: tokens,
  );

  void resetOnChange<T>(AsyncValue<T>? previous, AsyncValue<T> next) {
    if (previous is! AsyncData<T> ||
        next is! AsyncData<T> ||
        previous.value == next.value) {
      return;
    }
    // Fresh typed routes give the shell and every branch new navigator keys.
    config.value = routes();
    router.go(tokens);
  }

  ref.listen(currentWalletAccountAddressProvider, resetOnChange);
  ref.listen(currentClusterProvider, resetOnChange);
  ref.onDispose(() {
    router.dispose();
    config.dispose();
  });
  return router;
}
