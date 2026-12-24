import 'package:application/account.dart';
import 'package:application/token.dart';

import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'json_rpc_token_account_reader_config.dart';
import 'token_account_rpc.dart';
import 'token_account_subscription.dart';

class JsonRpcTokenAccountReader implements TokenAccountReader {
  const JsonRpcTokenAccountReader({
    required this.client,
    required this.webSocketClient,
    required this.associatedTokenAccountAddressDeriver,
    this.config = const JsonRpcTokenAccountReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final AssociatedTokenAccountAddressDeriver
  associatedTokenAccountAddressDeriver;
  final JsonRpcTokenAccountReaderConfig config;

  @override
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner) {
    final address = owner.toBase58();
    final rpc = TokenAccountRpc(
      client,
      address,
      associatedTokenAccountAddressDeriver,
    );
    final events = webSocketClient.subscribe({
      for (final program in TokenProgram.values)
        program: TokenAccountSubscription(
          address,
          program,
          commitment: TokenAccountRpc.commitment,
        ),
    });
    var slot = 0;
    var reconcile = true;
    final changed = <AccountAddress>{};
    var cancelled = false;
    return JsonRpcWatch<List<TokenAccount>>(
      refreshInterval: config.refreshInterval,
    ).watch(
      events: events,
      onCancel: () => cancelled = true,
      onNotification: (_, next) {
        if (next.slot > slot) slot = next.slot;
        if (next.address case final key?) {
          changed.add(key);
        } else {
          reconcile = true;
        }
      },
      read: ({required refreshAll}) async {
        // Keep notifications received during this read for the next pass.
        final updates = refreshAll || reconcile ? null : changed.toSet();
        changed.clear();
        reconcile = false;
        try {
          final response = await rpc.readTokens(
            slot,
            changed: updates,
            isCancelled: () => cancelled,
          );
          if (response.slot > slot) slot = response.slot;
          return response.accounts;
        } on Exception {
          reconcile = true;
          throw const TokenAccountReadFailed();
        }
      },
    );
  }
}
