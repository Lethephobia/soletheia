import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/program.dart';

import 'pmp_anchor_idl_decoder.dart';
import 'pmp_codama_idl_decoder.dart';
import 'pmp_idl_node.dart';

/// The publication source and the format of its contents are independent.
abstract final class PmpIdlDocument {
  static ProgramIdl? decode({
    required AccountAddress program,
    required AccountAddress address,
    required ProgramIdlSource source,
    required AccountAddress? authority,
    required String text,
  }) {
    final root = PmpIdlNode(jsonDecode(text));
    if (root.raw is! Map<String, dynamic>) return null;
    final codama = root['kind'].raw == 'rootNode';
    final fields = codama ? root['program'] : root;
    if (fields.raw is! Map<String, dynamic>) return null;
    if (fields['instructions'].raw is! List &&
        !(codama &&
            fields['kind'].raw == 'programNode' &&
            fields['instructions'].raw == null)) {
      return null;
    }
    final metadata = fields['metadata'].raw;
    final programId = codama
        ? fields['publicKey'].raw
        : fields['address'].raw ??
              (metadata is Map ? metadata['address'] : null);
    if (programId != null && programId != program.toBase58()) return null;

    // Anchor moved publication information into metadata. Codama keeps
    // program fields separate from the root document's schema version.
    String? publicationField(String key) {
      final value = !codama && metadata is Map
          ? metadata[key] ?? fields[key].raw
          : fields[key].raw;
      return value is String && value.trim().isNotEmpty ? value.trim() : null;
    }

    final legacyAnchor =
        !codama &&
        fields['version'].raw is String &&
        (metadata is! Map || metadata['spec'] == null);
    final name =
        publicationField('name') ??
        (codama ? publicationField('identifier') : null);
    return ProgramIdl(
      name: name == null ? null : ProgramName(name),
      version: publicationField('version'),
      address: address,
      source: source,
      authority: authority,
      json: ProgramIdlJson(text),
      instructions: fields.list(
        'instructions',
        codama
            ? PmpCodamaIdlDecoder.instruction
            : (node) =>
                  PmpAnchorIdlDecoder.instruction(node, legacy: legacyAnchor),
      ),
      accounts: fields.list(
        'accounts',
        codama ? PmpCodamaIdlDecoder.account : PmpAnchorIdlDecoder.account,
      ),
      pdas: {
        if (codama && fields['pdas'].raw != null)
          for (final pda in fields['pdas'].items)
            pda.name: PmpCodamaIdlDecoder.pda(pda),
      },
      types: codama
          ? fields.list('definedTypes', PmpCodamaIdlDecoder.typeDef)
          : fields.list('types', PmpAnchorIdlDecoder.typeDef),
      events: fields.list(
        'events',
        codama ? PmpCodamaIdlDecoder.event : PmpAnchorIdlDecoder.event,
      ),
      errors: fields.list('errors', (node) {
        final code = node['code'].unsigned;
        if (code > 0xffffffff) {
          throw const FormatException('Invalid IDL error code');
        }
        return ProgramIdlErrorCode(
          name: node.name,
          code: code,
          msg: node.optional<String>(codama ? 'message' : 'msg'),
          docs: node.docs,
        );
      }),
    );
  }
}
