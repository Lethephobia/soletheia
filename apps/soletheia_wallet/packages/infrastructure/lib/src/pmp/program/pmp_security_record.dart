import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:collection/collection.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

import '../../json_rpc/json_rpc_account_data.dart';
import 'pmp_document_bytes.dart';

/// The canonical PMP record with the security seed and a JSON document.
class PmpSecurityRecord {
  const PmpSecurityRecord._(
    this.authority,
    this.mutable,
    this._compression,
    this.source,
    this._payload,
  );

  static const programId = 'ProgM6JCCvbYkfKqJYHePx4xxSUSqJp7rh8Lyv7nk7S';
  static final _seed = Uint8List(16)..setAll(0, utf8.encode('security'));
  static const _headerLength = 96;
  static const url = 1;
  static const external = 2;
  final AccountAddress? authority;
  final bool mutable;
  final int _compression;
  final int source;
  final Uint8List _payload;

  static Future<String> canonicalAddress(AccountAddress program) async {
    final (address, _) = await getProgramDerivedAddress(
      programAddress: const Address(programId),
      seeds: [program.bytes, _seed],
    );
    return address.value;
  }

  static PmpSecurityRecord? read(
    AccountAddress program,
    JsonRpcAccountData? account,
  ) {
    if (account == null || account.owner.toBase58() != programId) return null;
    final bytes = account.bytes;
    // UTF-8 JSON is the PMP security document format.
    if (bytes.length < _headerLength ||
        bytes[0] != 2 ||
        !const ListEquality<int>().equals(
          bytes.sublist(1, 33),
          program.bytes,
        ) ||
        bytes[65] > 1 ||
        bytes[66] != 1 ||
        !const ListEquality<int>().equals(bytes.sublist(67, 83), _seed) ||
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
    return PmpSecurityRecord._(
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
    if (_compression == 0) {
      if (bytes.length > PmpDocumentBytes.limit) {
        throw const FormatException('Oversized PMP document');
      }
      return utf8.decode(bytes);
    }
    final codec = _compression == 1 ? gzip : zlib;
    final result = PmpDocumentBytes();
    final decoder = codec.decoder.startChunkedConversion(result);
    decoder.add(bytes);
    decoder.close();
    return result.decode();
  }

  ProgramMetadata? metadata(String address, String text) {
    final fields = jsonDecode(text);
    if (fields is! Map<String, dynamic>) return null;
    String? string(String key) {
      final value = fields[key];
      return value is String && value.isNotEmpty ? value : null;
    }

    Uri? uri(String key) {
      final value = string(key);
      if (value == null) return null;
      final uri = Uri.tryParse(value);
      return uri != null && uri.hasScheme ? uri : null;
    }

    List<String> strings(String key) {
      return switch (fields[key]) {
        final List<dynamic> values => values.whereType<String>().toList(),
        final String value =>
          value
              .split(',')
              .map((part) => part.trim())
              .where((part) => part.isNotEmpty)
              .toList(),
        _ => const [],
      };
    }

    ProgramMetadataUri? link(String key) {
      final value = uri(key);
      return value == null ? null : ProgramMetadataUri(value);
    }

    final logo = uri('logo');
    final name = string('name');
    final description = string('description');
    return ProgramMetadata(
      address: AccountAddress.fromBase58(address),
      authority: authority,
      mutable: mutable,
      name: name == null ? null : ProgramName(name),
      logo: logo == null ? null : ProgramLogoUri(logo),
      description: description == null ? null : ProgramDescription(description),
      notification: string('notification'),
      sdk: link('sdk'),
      projectUrl: link('project_url'),
      contacts: strings('contacts'),
      policy: link('policy'),
      preferredLanguages: strings('preferred_languages'),
      encryption: string('encryption'),
      sourceCode: link('source_code'),
      sourceRelease: string('source_release'),
      sourceRevision: string('source_revision'),
      auditors: strings('auditors'),
      acknowledgements: string('acknowledgements'),
      expiry: string('expiry'),
      version: string('version'),
    );
  }
}
