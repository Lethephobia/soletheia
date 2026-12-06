import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:collection/collection.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

import '../../json_rpc/json_rpc_account_data.dart';
import 'pmp_document_bytes.dart';
import 'pmp_seed.dart';

/// A UTF-8 JSON record published by the Program Metadata Program.
class PmpRecord {
  const PmpRecord._(
    this.authority,
    this.mutable,
    this._compression,
    this.source,
    this._payload,
  );

  static const programId = 'ProgM6JCCvbYkfKqJYHePx4xxSUSqJp7rh8Lyv7nk7S';
  static const _headerLength = 96;
  static const url = 1;
  static const external = 2;
  final AccountAddress? authority;
  final bool mutable;
  final int _compression;
  final int source;
  final Uint8List _payload;

  static Future<String> address(
    AccountAddress program,
    PmpSeed seed, {
    AccountAddress? authority,
  }) async {
    final (address, _) = await getProgramDerivedAddress(
      programAddress: const Address(programId),
      seeds: [
        program.bytes,
        if (authority != null) authority.bytes,
        seed.bytes,
      ],
    );
    return address.value;
  }

  static PmpRecord? read(
    AccountAddress program,
    PmpSeed seed,
    JsonRpcAccountData? account, {
    AccountAddress? expectedAuthority,
  }) {
    if (account == null || account.owner.toBase58() != programId) return null;
    final bytes = account.bytes;
    if (bytes.length < _headerLength ||
        bytes[0] != 2 ||
        !const ListEquality<int>().equals(
          bytes.sublist(1, 33),
          program.bytes,
        ) ||
        bytes[65] > 1 ||
        bytes[66] != (expectedAuthority == null ? 1 : 0) ||
        (expectedAuthority != null &&
            !const ListEquality<int>().equals(
              bytes.sublist(33, 65),
              expectedAuthority.bytes,
            )) ||
        !const ListEquality<int>().equals(bytes.sublist(67, 83), seed.bytes) ||
        bytes[83] != 1 ||
        bytes[84] > 2 ||
        bytes[85] != 1 ||
        bytes[86] > external) {
      return null;
    }
    final length = ByteData.sublistView(bytes).getUint32(87, Endian.little);
    if (length > bytes.length - _headerLength ||
        (bytes[86] == external && length != 40)) {
      return null;
    }
    final authority = Uint8List.sublistView(bytes, 33, 65);
    return PmpRecord._(
      authority.any((byte) => byte != 0) ? AccountAddress(authority) : null,
      bytes[65] == 1,
      bytes[84],
      bytes[86],
      Uint8List.sublistView(bytes, _headerLength, _headerLength + length),
    );
  }

  String? get externalAddress {
    if (source != external) return null;
    return AccountAddress(Uint8List.sublistView(_payload, 0, 32)).toBase58();
  }

  String text({Uint8List? externalBytes}) {
    var bytes = _payload;
    if (source == external) {
      if (externalBytes == null) {
        throw const FormatException('Missing external account');
      }
      final ref = ByteData.sublistView(_payload);
      final start = ref.getUint32(32, Endian.little);
      final length = ref.getUint32(36, Endian.little);
      final end = length == 0 ? externalBytes.length : start + length;
      if (end > externalBytes.length || start > end) {
        throw const FormatException('Invalid external data range');
      }
      bytes = Uint8List.sublistView(externalBytes, start, end);
    }
    return PmpDocumentBytes.unpack(bytes, _compression);
  }

  Uri? get documentUri {
    if (source != url) return null;
    final uri = Uri.tryParse(text());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw const FormatException('Invalid PMP document URL');
    }
    return uri;
  }
}
