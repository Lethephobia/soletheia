import 'package:application/program.dart';

import 'pmp_idl_node.dart';

/// Decodes Codama nodes without flattening their layout or discriminator rules.
abstract final class PmpCodamaIdlDecoder {
  static ProgramIdlInstruction instruction(
    PmpIdlNode node, {
    List<String> parents = const [],
  }) {
    return ProgramIdlInstruction.codama(
      name: node.name,
      parents: parents,
      docs: node.docs,
      discriminators: node.list('discriminators', _rule),
      accounts: node.list('accounts', _accountItem),
      arguments: node.list('arguments', _field),
      extraArguments: node.list('extraArguments', _field),
      remainingAccounts: node.list('remainingAccounts', _remaining),
      subInstructions: node.list('subInstructions', (child) {
        return instruction(child, parents: [...parents, node.name]);
      }),
      optionalAccountStrategy:
          node.optional<String>('optionalAccountStrategy') ?? 'programId',
    );
  }

  static ProgramIdlAccount account(PmpIdlNode node) {
    return ProgramIdlAccount.codama(
      name: node.name,
      docs: node.docs,
      data: _type(node['data']),
      size: node.decode('size', (size) => size.unsigned),
      pda: node.decode('pda', _linkName),
      discriminators: node.list('discriminators', _rule),
    );
  }

  static ProgramIdlEvent event(PmpIdlNode node) {
    return ProgramIdlEvent.codama(
      name: node.name,
      docs: node.docs,
      data: _type(node['data']),
      discriminators: node.list('discriminators', _rule),
    );
  }

  static ProgramIdlTypeDef typeDef(PmpIdlNode node) {
    return ProgramIdlTypeDef(
      name: node.name,
      docs: node.docs,
      type: _type(node['type']),
    );
  }

  static ProgramIdlDiscriminatorRule _rule(PmpIdlNode node) {
    return switch (node.kind) {
      'fieldDiscriminatorNode' => ProgramIdlDiscriminatorRule.field(
        name: node.name,
        offset: node['offset'].unsigned,
      ),
      'sizeDiscriminatorNode' => ProgramIdlDiscriminatorRule.size(
        node['size'].unsigned,
      ),
      'constantDiscriminatorNode' => ProgramIdlDiscriminatorRule.constant(
        offset: node['offset'].unsigned,
        constant: _value(node['constant']),
      ),
      final kind => ProgramIdlDiscriminatorRule.unknown(kind),
    };
  }

  static ProgramIdlSigner _signer(PmpIdlNode node) {
    return switch (node.raw) {
      true => ProgramIdlSigner.required,
      false => ProgramIdlSigner.notRequired,
      'either' => ProgramIdlSigner.either,
      _ => throw const FormatException('Invalid Codama signer'),
    };
  }

  static ProgramIdlInstructionAccount _accountItem(PmpIdlNode node) {
    return ProgramIdlInstructionAccount.codama(
      name: node.name,
      docs: node.docs,
      isSigner: _signer(node['isSigner']),
      isWritable: node['isWritable'].asValue<bool>(),
      isOptional: node.optional<bool>('isOptional') ?? false,
      accountLink: node.decode('accountLink', _linkName),
      defaultValue: node.decode('defaultValue', _value),
    );
  }

  static ProgramIdlRemainingAccounts _remaining(PmpIdlNode node) {
    return ProgramIdlRemainingAccounts(
      docs: node.docs,
      value: _value(node['value']),
      isOptional: node.optional<bool>('isOptional') ?? false,
      isWritable: node.optional<bool>('isWritable') ?? false,
      isSigner:
          node.decode('isSigner', _signer) ?? ProgramIdlSigner.notRequired,
    );
  }

  static ProgramIdlField _field(PmpIdlNode node) {
    return ProgramIdlField(
      name: node.name,
      docs: node.docs,
      type: _type(node['type']),
      defaultValue: node.decode('defaultValue', _value),
      defaultValueStrategy: node.optional<String>('defaultValueStrategy'),
    );
  }

  static ProgramIdlType _type(PmpIdlNode node) {
    return switch (node.kind) {
      'publicKeyTypeNode' => const ProgramIdlType.primitive('pubkey'),
      'bytesTypeNode' => const ProgramIdlType.primitive('bytes'),
      'numberTypeNode' => ProgramIdlType.number(
        format: node['format'].asValue<String>(),
        endian: node['endian'].asValue<String>(),
      ),
      'stringTypeNode' => ProgramIdlType.string(
        node['encoding'].asValue<String>(),
      ),
      'booleanTypeNode' => ProgramIdlType.boolean(_type(node['size'])),
      'definedTypeLinkNode' => ProgramIdlType.defined(name: node.name),
      'structTypeNode' => ProgramIdlType.struct(node.list('fields', _field)),
      'tupleTypeNode' => ProgramIdlType.tuple(node.list('items', _type)),
      'enumTypeNode' => ProgramIdlType.enumeration(
        variants: node.list('variants', _variant),
        size: _type(node['size']),
      ),
      'optionTypeNode' => ProgramIdlType.option(
        item: _type(node['item']),
        prefix: _type(node['prefix']),
        fixed: node.optional<bool>('fixed') ?? false,
      ),
      'remainderOptionTypeNode' => ProgramIdlType.remainderOption(
        _type(node['item']),
      ),
      'zeroableOptionTypeNode' => ProgramIdlType.zeroableOption(
        item: _type(node['item']),
        zeroValue: node.decode('zeroValue', _value),
      ),
      'arrayTypeNode' => ProgramIdlType.array(
        item: _type(node['item']),
        count: _count(node['count']),
      ),
      'setTypeNode' => ProgramIdlType.set(
        item: _type(node['item']),
        count: _count(node['count']),
      ),
      'mapTypeNode' => ProgramIdlType.map(
        key: _type(node['key']),
        value: _type(node['value']),
        count: _count(node['count']),
      ),
      'fixedSizeTypeNode' => ProgramIdlType.fixedSize(
        type: _type(node['type']),
        size: node['size'].unsigned,
      ),
      'sizePrefixTypeNode' => ProgramIdlType.sizePrefix(
        type: _type(node['type']),
        prefix: _type(node['prefix']),
      ),
      'hiddenPrefixTypeNode' => ProgramIdlType.hiddenPrefix(
        type: _type(node['type']),
        prefix: node.list('prefix', _value),
      ),
      'hiddenSuffixTypeNode' => ProgramIdlType.hiddenSuffix(
        type: _type(node['type']),
        suffix: node.list('suffix', _value),
      ),
      'preOffsetTypeNode' => ProgramIdlType.preOffset(
        type: _type(node['type']),
        offset: node['offset'].asValue<int>(),
        strategy: node['strategy'].asValue<String>(),
      ),
      'postOffsetTypeNode' => ProgramIdlType.postOffset(
        type: _type(node['type']),
        offset: node['offset'].asValue<int>(),
        strategy: node['strategy'].asValue<String>(),
      ),
      'amountTypeNode' => ProgramIdlType.amount(
        number: _type(node['number']),
        decimals: node['decimals'].unsigned,
        unit: node.optional<String>('unit'),
      ),
      'solAmountTypeNode' => ProgramIdlType.solAmount(_type(node['number'])),
      'dateTimeTypeNode' => ProgramIdlType.dateTime(_type(node['number'])),
      'sentinelTypeNode' => ProgramIdlType.sentinel(
        type: _type(node['type']),
        sentinel: _value(node['sentinel']),
      ),
      final kind => ProgramIdlType.unknown(kind),
    };
  }

  static ProgramIdlEnumVariant _variant(PmpIdlNode node) {
    return ProgramIdlEnumVariant(
      name: node.name,
      docs: node.docs,
      discriminator: node.decode('discriminator', (value) => value.unsigned),
      type: switch (node.kind) {
        'enumEmptyVariantTypeNode' => null,
        'enumStructVariantTypeNode' => _type(node['struct']),
        'enumTupleVariantTypeNode' => _type(node['tuple']),
        final kind => ProgramIdlType.unknown(kind),
      },
    );
  }

  static ProgramIdlCount _count(PmpIdlNode node) {
    return switch (node.kind) {
      'fixedCountNode' => ProgramIdlCount.fixed(node['value'].unsigned),
      'prefixedCountNode' => ProgramIdlCount.prefixed(_type(node['prefix'])),
      'remainderCountNode' => const ProgramIdlCount.remainder(),
      _ => throw const FormatException('Invalid Codama count'),
    };
  }

  static String _linkName(PmpIdlNode link) {
    final program = link.decode('program', (program) => program.name);
    return program == null ? link.name : '$program.${link.name}';
  }

  static ProgramIdlPda pda(PmpIdlNode node) {
    return ProgramIdlPda(
      seeds: node.list('seeds', (seed) {
        return switch (seed.kind) {
          'variablePdaSeedNode' => ProgramIdlSeed.variable(seed.name),
          'constantPdaSeedNode' => ProgramIdlSeed.value(_value(seed['value'])),
          final kind => ProgramIdlSeed.value(ProgramIdlValue.unknown(kind)),
        };
      }),
      program: node.decode('programId', (program) {
        return ProgramIdlSeed.value(ProgramIdlValue.publicKey(program.address));
      }),
    );
  }

  static ProgramIdlValue _pdaValue(PmpIdlNode node) {
    final target = node['pda'];
    return ProgramIdlValue.pda(
      name: target.name,
      program: target.decode('program', (program) => program.name),
      definition: target.kind == 'pdaNode' ? pda(target) : null,
      seeds: {
        if (node['seeds'].raw != null)
          for (final seed in node['seeds'].items)
            seed.name: _value(seed['value']),
      },
      programId: node.decode('programId', _value),
    );
  }

  static ProgramIdlValue _value(PmpIdlNode node) {
    return switch (node.kind) {
      'numberValueNode' => ProgramIdlValue.number(
        node['number'].asValue<num>(),
      ),
      'stringValueNode' => ProgramIdlValue.string(
        node['string'].asValue<String>(),
      ),
      'booleanValueNode' => ProgramIdlValue.boolean(
        node['boolean'].asValue<bool>(),
      ),
      'bytesValueNode' => ProgramIdlValue.bytes(
        data: node['data'].asValue<String>(),
        encoding: node['encoding'].asValue<String>(),
      ),
      'publicKeyValueNode' => ProgramIdlValue.publicKey(
        node['publicKey'].address,
      ),
      'arrayValueNode' => ProgramIdlValue.array(node.list('items', _value)),
      'constantValueNode' => ProgramIdlValue.constant(
        type: _type(node['type']),
        value: _value(node['value']),
      ),
      'pdaValueNode' => _pdaValue(node),
      'programIdValueNode' => const ProgramIdlValue.programId(),
      'dataValueNode' => ProgramIdlValue.argument(
        node['path'].asValue<String>(),
      ),
      'argumentValueNode' => ProgramIdlValue.argument(node.name),
      'accountValueNode' => ProgramIdlValue.account(node.name),
      'accountFieldValueNode' => ProgramIdlValue.accountField(
        account: node['account'].asValue<String>(),
        path: node.optional<String>('path'),
      ),
      'injectedValueNode' => ProgramIdlValue.injected(
        node['key'].asValue<String>(),
      ),
      'identityValueNode' => const ProgramIdlValue.identity(),
      'payerValueNode' => const ProgramIdlValue.payer(),
      'noneValueNode' => const ProgramIdlValue.none(),
      final kind => ProgramIdlValue.unknown(kind),
    };
  }
}
