import 'package:application/account.dart';
import 'package:application/token.dart';

import '../account_slot_subscription.dart';
import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'json_rpc_token_account_reader_config.dart';
import 'token_account_rpc.dart';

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
        program: AccountSlotSubscription.program(
          address,
          programId: program.programId,
          commitment: TokenAccountRpc.commitment,
        ),
    });
    var slot = 0;
    var cancelled = false;
    return JsonRpcWatch<List<TokenAccount>>(
      refreshInterval: config.refreshInterval,
    ).watch(
      events: events,
      onCancel: () => cancelled = true,
      onNotification: (_, next) {
        if (next > slot) slot = next;
      },
      read: ({required refreshAll}) async {
        try {
          final response = await rpc.readTokens(
            slot,
            isCancelled: () => cancelled,
          );
          if (response.slot > slot) slot = response.slot;
          return response.accounts;
        } on Exception {
          throw const TokenAccountReadFailed();
        }
      },
    );
  }
}
