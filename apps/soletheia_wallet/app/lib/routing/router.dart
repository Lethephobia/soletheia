import 'package:application/account.dart' show AccountAddress;
import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account.dart';
import '../account/account_menu_button.dart';
import '../l10n.dart';
import '../responsive.dart';
import '../shell/account.dart';
import '../shell/account_list.dart';
import '../shell/token_list.dart';
import '../view/account_list.dart';
import '../view/cluster_switch.dart';
import '../view/metadata_account_detail.dart';
import '../view/mint_detail.dart';
import '../view/mnemonic_account_creation.dart';
import '../view/mnemonic_account_derivation.dart';
import '../view/mnemonic_account_import.dart';
import '../view/mnemonic_account_list.dart';
import '../view/nft_detail.dart';
import '../view/onboarding.dart';
import '../view/private_key_account_import.dart';
import '../view/private_key_account_list.dart';
import '../view/program_detail.dart';
import '../view/receive.dart';
import '../view/rpc_endpoint_edit.dart';
import '../view/rpc_endpoints.dart';
import '../view/scan.dart';
import '../view/settings.dart';
import '../view/swap.dart';
import '../view/token_account_detail.dart';
import '../view/token_holding_detail.dart';
import '../view/token_list.dart';
import '../view/transaction_detail.dart';
import '../view/transaction_history.dart';

part 'account/account_shell_route.dart';
part 'account/token_branch.dart';
part 'account/trade_branch.dart';
part 'account/trade_route.dart';
part 'account/transaction_history_branch.dart';
part 'account_list/account_list_route.dart';
part 'account_list/account_list_shell_route.dart';
part 'account_list/mnemonic_account_list_route.dart';
part 'account_list/private_key_account_list_route.dart';
part 'root/add_account_route.dart';
part 'root/cluster_switch_route.dart';
part 'root/licenses_route.dart';
part 'root/mnemonic_account_creation_route.dart';
part 'root/mnemonic_account_derivation_route.dart';
part 'root/mnemonic_account_import_route.dart';
part 'root/onboarding_route.dart';
part 'root/private_key_account_import_route.dart';
part 'root/receive_route.dart';
part 'root/rpc_endpoint_edit_route.dart';
part 'root/rpc_endpoints_route.dart';
part 'root/scan_route.dart';
part 'root/settings_route.dart';
part 'token_list/metadata_account_detail_route.dart';
part 'token_list/mint_detail_route.dart';
part 'token_list/nft_detail_route.dart';
part 'token_list/program_detail_route.dart';
part 'token_list/token_account_detail_route.dart';
part 'token_list/token_holding_detail_route.dart';
part 'token_list/token_list_route.dart';
part 'token_list/token_list_shell_route.dart';
part 'transaction_history/transaction_detail_route.dart';
part 'transaction_history/transaction_history_route.dart';
part 'transaction_history/transaction_history_shell_route.dart';
part 'router.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final initiallyHasAccounts = ref
      .read(accountsProvider)
      .requireValue
      .isNotEmpty;
  AccountAddress? holdingOwner;
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: const TokenListRoute().location,
    redirect: (context, state) {
      final selection = ref.read(currentAccountAddressProvider);
      final hasAccounts = selection.hasValue
          ? selection.value != null
          : initiallyHasAccounts;
      final onboarding = OnboardingRoute.contains(state.uri);
      if (!hasAccounts && !onboarding) return const OnboardingRoute().location;
      if (hasAccounts && onboarding) return const TokenListRoute().location;

      final owner = selection.value;
      final tokens = const TokenListRoute().location;
      if (state.uri.path == tokens) {
        holdingOwner = null;
      } else if ((state.pathParameters.containsKey('mint') ||
              state.pathParameters.containsKey('assetId')) &&
          owner != null) {
        if (holdingOwner != null && holdingOwner != owner) {
          holdingOwner = null;
          final segments = state.uri.pathSegments;
          final accounts = segments.indexOf(
            const AccountListRoute().subLocation,
          );
          if (accounts < 0) return tokens;
          // Keep an open account picker, but detach it from the old holding.
          return state.uri
              .replace(
                pathSegments: [
                  '',
                  ...Uri.parse(tokens).pathSegments,
                  ...segments.skip(accounts),
                ],
              )
              .toString();
        }
        holdingOwner = owner;
      }
      return null;
    },
    routes: $appRoutes,
  );
  ref.onDispose(router.dispose);
  return router;
}
