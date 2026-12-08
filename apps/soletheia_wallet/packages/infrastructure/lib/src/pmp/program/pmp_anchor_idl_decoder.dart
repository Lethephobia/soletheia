import 'dart:convert';

import 'package:application/program.dart';
import 'package:crypto/crypto.dart';

import 'pmp_idl_node.dart';

/// Decodes current Anchor IDLs and legacy inline account and event layouts.
abstract final class PmpAnchorIdlDecoder {
  static final _wordBoundary = RegExp(
    r'(?<=[a-z0-9])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])',
  );
  static const _legacyDiscriminatorLength = 8;

  static ProgramIdlInstruction instruction(
    PmpIdlNode node, {
    required bool legacy,
  }) {
    return ProgramIdlInstruction.anchor(
      name: node.name,
      docs: node.docs,
      discriminator:
          _discriminator(node) ??
          (legacy ? _legacyInstructionDiscriminator(node.name) : null),
      accounts: node.list('accounts', _accountItem),
      args: node.list('args', _field),
      returns: node.decode('returns', _type),
    );
  }

  // Legacy Anchor IDLs omit the wire tag. Use the same global namespace
  // and snake_case conversion as Anchor's legacy IDL converter.
  static ProgramIdlDiscriminator _legacyInstructionDiscriminator(String name) {
    final snakeCase = name.replaceAll(_wordBoundary, '_').toLowerCase();
    final hash = sha256.convert(utf8.encode('global:$snakeCase'));
    return ProgramIdlDiscriminator(
      hash.bytes.sublist(0, _legacyDiscriminatorLength),
    );
  }

  static ProgramIdlAccount account(PmpIdlNode node) {
    return ProgramIdlAccount.anchor(
      name: node.name,
      docs: node.docs,
      discriminator: _discriminator(node),
      type: node.decode('type', _type),
    );
  }

  static ProgramIdlEvent event(PmpIdlNode node) {
    return ProgramIdlEvent.anchor(
      name: node.name,
      docs: node.docs,
      discriminator: _discriminator(node),
      fields: node.list('fields', _field),
    );
  }

  static ProgramIdlDiscriminator? _discriminator(PmpIdlNode node) {
    return node.decode(
      'discriminator',
      (value) => ProgramIdlDiscriminator(value.bytes),
    );
  }

  static ProgramIdlInstructionAccount _accountItem(PmpIdlNode node) {
    if (node['accounts'].raw != null) {
      return ProgramIdlInstructionAccount.composite(
        name: node.name,
        accounts: node.list('accounts', _accountItem),
      );
    }
    return ProgramIdlInstructionAccount.single(
      name: node.name,
      docs: node.docs,
      writable:
          node.optional<bool>('writable') ??
          node.optional<bool>('isMut') ??
          false,
      signer:
          node.optional<bool>('signer') ??
          node.optional<bool>('isSigner') ??
          false,
      optional:
          node.optional<bool>('optional') ??
          node.optional<bool>('isOptional') ??
          false,
      address: node.decode('address', (address) => address.address),
      relations: node.list(
        'relations',
        (relation) => relation.asValue<String>(),
      ),
      pda: node.decode('pda', (pda) {
        return ProgramIdlPda(
          seeds: pda.list('seeds', _seed),
          program:
              pda.decode('program', _seed) ?? pda.decode('programId', _seed),
        );
      }),
    );
  }

  static ProgramIdlSeed _seed(PmpIdlNode node) {
    return switch (node.kind) {
      'const' when node['type'].raw != null => ProgramIdlSeed.legacyConstant(
        type: _type(node['type']),
        value: _constant(node['value']),
      ),
      'const' => ProgramIdlSeed.constant(node['value'].bytes),
      'account' => ProgramIdlSeed.account(
        path: node['path'].asValue<String>(),
        account: node.optional<String>('account'),
      ),
      'arg' => ProgramIdlSeed.arg(node['path'].asValue<String>()),
      _ => throw const FormatException('Invalid PDA seed'),
    };
  }

  static ProgramIdlValue _constant(PmpIdlNode node) {
    return switch (node.raw) {
      final String value => ProgramIdlValue.string(value),
      final num value => ProgramIdlValue.number(value),
      final bool value => ProgramIdlValue.boolean(value),
      List() => ProgramIdlValue.array(node.items.map(_constant).toList()),
      _ => throw const FormatException('Invalid seed literal'),
    };
  }

  static ProgramIdlField _field(PmpIdlNode node) {
    return ProgramIdlField(
      name: node.name,
      docs: node.docs,
      type: _type(node['type']),
      index: node.optional<bool>('index'),
    );
  }

  static ProgramIdlTypeDef typeDef(PmpIdlNode node) {
    final serialization = node['serialization'].raw;
    return ProgramIdlTypeDef(
      name: node.name,
      docs: node.docs,
      type: _type(node['type']),
      serialization: switch (serialization) {
        null => 'borsh',
        final String name => name,
        {'custom': final String name} => name,
        _ => throw const FormatException('Invalid serialization'),
      },
      repr: node.decode('repr', (repr) {
        return ProgramIdlRepr(
          kind: repr.kind,
          packed: repr.optional<bool>('packed') ?? false,
          align: repr.decode('align', (align) => align.unsigned),
        );
      }),
      generics: node.list('generics', (generic) {
        return switch (generic.kind) {
          'type' => ProgramIdlTypeDefGeneric.type(generic.name),
          'const' => ProgramIdlTypeDefGeneric.constant(
            name: generic.name,
            type: generic['type'].asValue<String>(),
          ),
          _ => throw const FormatException('Invalid generic parameter'),
        };
      }),
    );
  }

  static ProgramIdlType _type(PmpIdlNode node) {
    return switch (node.raw) {
      final String name => ProgramIdlType.primitive(name),
      {'option': _} => ProgramIdlType.option(item: _type(node['option'])),
      {'coption': _} => ProgramIdlType.cOption(_type(node['coption'])),
      {'vec': _} => ProgramIdlType.vec(_type(node['vec'])),
      {'array': [_, final length]} => ProgramIdlType.array(
        item: _type(node['array'].items.first),
        count: switch (length) {
          final int size when size >= 0 => ProgramIdlCount.fixed(size),
          {'generic': final String name} => ProgramIdlCount.generic(name),
          _ => throw const FormatException('Invalid array length'),
        },
      ),
      {'generic': final String name} => ProgramIdlType.generic(name),
      {'defined': final String name} => ProgramIdlType.defined(name: name),
      {'defined': _} => ProgramIdlType.defined(
        name: node['defined'].name,
        generics: node['defined'].list('generics', _genericArg),
      ),
      {'kind': 'struct'} => _fields(node),
      {'kind': 'enum'} => ProgramIdlType.enumeration(
        variants: node.list('variants', (variant) {
          return ProgramIdlEnumVariant(
            name: variant.name,
            docs: variant.docs,
            type: variant['fields'].raw == null ? null : _fields(variant),
          );
        }),
      ),
      {'kind': 'type'} => ProgramIdlType.alias(_type(node['alias'])),
      {'kind': 'alias'} => ProgramIdlType.alias(_type(node['value'])),
      final Map<String, dynamic> fields when fields.isNotEmpty =>
        ProgramIdlType.unknown(
          node.optional<String>('kind') ?? fields.keys.first,
        ),
      _ => throw const FormatException('Invalid Anchor type'),
    };
  }

  static ProgramIdlType _fields(PmpIdlNode node) {
    final fields = node['fields'].raw;
    if (fields == null || fields is List && fields.isEmpty) {
      return const ProgramIdlType.struct([]);
    }
    if (fields case [{'name': _, 'type': _}, ...]) {
      return ProgramIdlType.struct(node.list('fields', _field));
    }
    return ProgramIdlType.tuple(node.list('fields', _type));
  }

  static ProgramIdlGenericArg _genericArg(PmpIdlNode node) {
    return switch (node.kind) {
      'type' => ProgramIdlGenericArg.type(_type(node['type'])),
      'const' => ProgramIdlGenericArg.constant(node['value'].asValue<String>()),
      _ => throw const FormatException('Invalid generic argument'),
    };
  }
}
