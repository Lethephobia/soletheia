import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:collection/collection.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

import '../../json_rpc/json_rpc_account_data.dart';
import 'pmp_document_bytes.dart';

/// Legacy Anchor IDLs are stored at a seeded address owned by the program.
abstract final class AnchorIdlAccount {
  static const _discriminator = [24, 70, 98, 191, 58, 144, 123, 158];
  static const _headerLength = 44;
  static const _zlib = 2;

  static Future<String> address(AccountAddress program) async {
    final owner = Address(program.toBase58());
    final (base, _) = await getProgramDerivedAddress(
      programAddress: owner,
      seeds: const [],
    );
    final address = await createAddressWithSeed(
      baseAddress: base,
      programAddress: owner,
      seed: 'anchor:idl',
    );
    return address.value;
  }

  static ({AccountAddress? authority, String text})? read(
    AccountAddress program,
    JsonRpcAccountData account,
  ) {
    final bytes = account.bytes;
    if (account.owner != program ||
        bytes.length < _headerLength ||
        !const ListEquality<int>().equals(
          bytes.sublist(0, 8),
          _discriminator,
        )) {
      return null;
    }
    final length = ByteData.sublistView(bytes).getUint32(40, Endian.little);
    if (length == 0 || length > bytes.length - _headerLength) return null;
    final authority = Uint8List.sublistView(bytes, 8, 40);
    final payload = Uint8List.sublistView(
      bytes,
      _headerLength,
      _headerLength + length,
    );
    return (
      authority: authority.any((byte) => byte != 0)
          ? AccountAddress(authority)
          : null,
      text: PmpDocumentBytes.unpack(payload, _zlib),
    );
  }
}
