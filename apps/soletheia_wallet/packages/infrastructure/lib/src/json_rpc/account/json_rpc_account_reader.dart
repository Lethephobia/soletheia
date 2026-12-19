import 'package:application/account.dart';
import 'package:application/token.dart';

import '../json_rpc_client.dart';
import '../json_rpc_web_socket_client.dart';
import '../token/get_slot_leader.dart';
import '../token/simulate_metadata_emit.dart';
import '../token/token_metadata_fields.dart';
import 'account_decoder.dart';
import 'account_watch.dart';
import 'json_rpc_account_reader_config.dart';

class JsonRpcAccountReader implements AccountReader {
  const JsonRpcAccountReader({
    required this.client,
    required this.webSocketClient,
    required this.associatedTokenAccountAddressDeriver,
    this.config = const JsonRpcAccountReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final AssociatedTokenAccountAddressDeriver
  associatedTokenAccountAddressDeriver;
  final JsonRpcAccountReaderConfig config;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    return watchMany({address}).map((snapshot) => snapshot[address]);
  }

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) {
    if (addresses.isEmpty) return Stream.value(const {});
    return AccountWatch(
      client,
      AccountDecoder(associatedTokenAccountAddressDeriver),
      webSocketClient,
      config,
      addresses,
    ).stream;
  }

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async {
    try {
      final feePayer = (await client.call(const GetSlotLeader())).result;
      final bytes = await SimulateMetadataEmit(
        address: account.address.toBase58(),
        owner: account.owner.toBase58(),
        feePayer: feePayer,
      ).read(client);
      if (bytes == null) return null;
      final fields = TokenMetadataFields.readTokenMetadata(bytes);
      if (fields == null) return null;
      return TokenMetadataAccount(
        mint: fields.mint,
        metadata: fields.toMetadata(
          TokenMetadataSource.emit(
            address: account.address,
            owner: account.owner,
          ),
        ),
        lamports: account.lamports,
        data: account.data,
      );
    } on Exception catch (error) {
      throw AccountReadFailed(error);
    }
  }
}
