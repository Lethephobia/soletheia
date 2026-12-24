import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final program = AccountAddress(Uint8List(32)..last = 7);
  TransactionInstruction call(List<int> bytes) {
    return TransactionInstruction(
      programIdIndex: TransactionAccountIndex(0),
      accounts: const [],
      data: InstructionData(Uint8List.fromList(bytes)),
    );
  }

  ProgramIdl idl(List<ProgramIdlInstruction> instructions) {
    return ProgramIdl(
      address: program,
      source: ProgramIdlSource.canonicalPmp,
      authority: null,
      json: const ProgramIdlJson('{}'),
      instructions: instructions,
    );
  }

  test('keeps Codama roles aligned when optional accounts are omitted', () {
    const authority = ProgramIdlInstructionAccount.codama(
      name: 'authority',
      isWritable: false,
      isSigner: ProgramIdlSigner.required,
    );
    const optional = ProgramIdlInstructionAccount.codama(
      name: 'delegate',
      docs: ['Optional delegate.'],
      isWritable: false,
      isSigner: ProgramIdlSigner.notRequired,
      isOptional: true,
    );
    const recipient = ProgramIdlInstructionAccount.codama(
      name: 'recipient',
      docs: ['Receives the transfer.'],
      isWritable: true,
      isSigner: ProgramIdlSigner.notRequired,
    );
    final document = idl(const [
      ProgramIdlInstruction.codama(
        name: 'send',
        discriminators: [ProgramIdlDiscriminatorRule.size(1)],
        optionalAccountStrategy: 'omitted',
        accounts: [authority, optional, recipient],
      ),
    ]);
    List<DecodedInstructionAccount>? roles(int count) {
      final instruction = TransactionInstruction(
        programIdIndex: TransactionAccountIndex(0),
        accounts: List.generate(count, TransactionAccountIndex.new),
        data: InstructionData(Uint8List(1)),
      );
      return instruction.decode(document)!.accounts;
    }

    expect(roles(1), isNull);
    expect(roles(2), const [
      DecodedInstructionAccount(name: 'authority'),
      DecodedInstructionAccount(
        name: 'recipient',
        docs: ['Receives the transfer.'],
      ),
    ]);
    for (final count in [3, 4]) {
      expect(roles(count)!.map((role) => role.name), [
        'authority',
        'delegate',
        'recipient',
      ]);
      expect(roles(count)![1].docs, ['Optional delegate.']);
    }
  });

  test('does not guess which of two optional accounts was omitted', () {
    final document = idl(const [
      ProgramIdlInstruction.codama(
        name: 'send',
        discriminators: [ProgramIdlDiscriminatorRule.size(0)],
        optionalAccountStrategy: 'omitted',
        accounts: [
          ProgramIdlInstructionAccount.codama(
            name: 'source',
            isWritable: true,
            isSigner: ProgramIdlSigner.notRequired,
            isOptional: true,
          ),
          ProgramIdlInstructionAccount.codama(
            name: 'destination',
            isWritable: true,
            isSigner: ProgramIdlSigner.notRequired,
            isOptional: true,
          ),
        ],
      ),
    ]);
    final instruction = TransactionInstruction(
      programIdIndex: TransactionAccountIndex(0),
      accounts: [TransactionAccountIndex(1)],
      data: InstructionData(Uint8List(0)),
    );
    expect(instruction.decode(document)!.accounts, isNull);
  });

  test(
    'decodes Anchor arguments, named layouts and exact unsigned amounts',
    () {
      final document =
          idl(const [
            ProgramIdlInstruction.anchor(
              name: 'send',
              discriminator: ProgramIdlDiscriminator([4, 9]),
              args: [
                ProgramIdlField(
                  name: 'recipient',
                  docs: ['Recipient address.'],
                  type: ProgramIdlType.primitive('pubkey'),
                ),
                ProgramIdlField(
                  name: 'params',
                  type: ProgramIdlType.defined(name: 'Params'),
                ),
              ],
            ),
          ]).copyWith(
            types: const [
              ProgramIdlTypeDef(
                name: 'Params',
                type: ProgramIdlType.struct([
                  ProgramIdlField(
                    name: 'amount',
                    type: ProgramIdlType.primitive('u64'),
                  ),
                  ProgramIdlField(
                    name: 'memo',
                    type: ProgramIdlType.option(
                      item: ProgramIdlType.primitive('string'),
                    ),
                  ),
                  ProgramIdlField(
                    name: 'flags',
                    type: ProgramIdlType.vec(ProgramIdlType.primitive('bool')),
                  ),
                  ProgramIdlField(
                    name: 'mode',
                    type: ProgramIdlType.enumeration(
                      variants: [
                        ProgramIdlEnumVariant(name: 'Auto'),
                        ProgramIdlEnumVariant(
                          name: 'Limit',
                          type: ProgramIdlType.primitive('i16'),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ],
          );
      final data = [
        4,
        9,
        ...List.filled(31, 0),
        7,
        ...List.filled(8, 255),
        1,
        2,
        0,
        0,
        0,
        104,
        105,
        2,
        0,
        0,
        0,
        1,
        0,
        1,
        254,
        255,
      ];
      final decoded = call(data).decode(document)!;
      expect(decoded.definition.name, 'send');
      expect(decoded.arguments!.first.docs, ['Recipient address.']);
      expect(decoded.arguments!.map((arg) => arg.name), [
        'recipient',
        'params',
      ]);
      expect(
        decoded.arguments!.last.type,
        const ProgramIdlType.defined(name: 'Params'),
      );
      final params = decoded.arguments!.last.value as StructInstructionValue;
      expect(
        params.fields['amount'],
        DecodedInstructionValue.integer(BigInt.parse('18446744073709551615')),
      );
      expect(
        decoded.arguments!.first.value,
        DecodedInstructionValue.publicKey(program),
      );
      expect(params.toJsonValue(), {
        'amount': '18446744073709551615',
        'memo': 'hi',
        'flags': [true, false],
        'mode': {'Limit': -2},
      });
      for (final invalid in [
        data.sublist(0, data.length - 1),
        [...data, 0],
      ]) {
        expect(call(invalid).decode(document)!.arguments, isNull);
      }
      expect(call([5, 9]).decode(document), isNull);
    },
  );

  test('preserves optional public keys and encodes nested keys as Base58', () {
    const key = ProgramIdlType.primitive('publicKey');
    final document = idl(const [
      ProgramIdlInstruction.anchor(
        name: 'configure',
        discriminator: ProgramIdlDiscriminator([1]),
        args: [
          ProgramIdlField(
            name: 'owner',
            type: ProgramIdlType.option(item: key),
          ),
          ProgramIdlField(name: 'keys', type: ProgramIdlType.vec(key)),
          ProgramIdlField(
            name: 'data',
            type: ProgramIdlType.primitive('bytes'),
          ),
        ],
      ),
    ]);
    final arguments = call([
      1,
      1,
      ...program.bytes,
      1,
      0,
      0,
      0,
      ...program.bytes,
      2,
      0,
      0,
      0,
      0,
      255,
    ]).decode(document)!.arguments!;
    expect(arguments.first.value, DecodedInstructionValue.publicKey(program));
    expect(arguments[1].value.toJsonValue(), [program.toBase58()]);
    expect(arguments.last.value.toJsonValue(), [0, 255]);
    final absent = call([1, 0, ...List.filled(8, 0)]).decode(document)!;
    expect(absent.arguments!.first.value, const DecodedInstructionValue.none());
  });

  test('decodes Codama wire arguments without the tag or extra arguments', () {
    const u8 = ProgramIdlType.number(format: 'u8', endian: 'le');
    final document = idl(const [
      ProgramIdlInstruction.codama(
        name: 'setLimit',
        discriminators: [
          ProgramIdlDiscriminatorRule.field(name: 'tag', offset: 0),
        ],
        arguments: [
          ProgramIdlField(
            name: 'tag',
            docs: ['Hidden discriminator.'],
            type: u8,
            defaultValue: ProgramIdlValue.number(2),
          ),
          ProgramIdlField(
            name: 'units',
            docs: ['Compute unit limit.'],
            type: ProgramIdlType.number(format: 'u32', endian: 'le'),
          ),
          ProgramIdlField(
            name: 'name',
            type: ProgramIdlType.sizePrefix(
              type: ProgramIdlType.string('utf8'),
              prefix: u8,
            ),
          ),
          ProgramIdlField(
            name: 'index',
            type: ProgramIdlType.number(format: 'u16', endian: 'be'),
          ),
        ],
        extraArguments: [ProgramIdlField(name: 'helper', type: u8)],
      ),
    ]);
    final result = call([2, 64, 13, 3, 0, 1, 65, 1, 2]).decode(document)!;
    expect(result.arguments!.first.docs, ['Compute unit limit.']);
    expect(result.arguments!.map((arg) => arg.name), [
      'units',
      'name',
      'index',
    ]);
    expect(
      result.arguments!.first.type,
      const ProgramIdlType.number(format: 'u32', endian: 'le'),
    );
    expect(
      result.arguments!.first.value,
      DecodedInstructionValue.integer(BigInt.from(200000)),
    );
    expect(
      result.arguments![1].value,
      const DecodedInstructionValue.string('A'),
    );
    expect(
      result.arguments!.last.value,
      DecodedInstructionValue.integer(BigInt.from(258)),
    );
    expect(
      call([2, 64, 13, 3, 0, 1, 255, 1, 2]).decode(document)!.arguments,
      isNull,
    );
  });

  test(
    'rejects unsafe or unsupported layouts without losing the definition',
    () {
      const recursive = ProgramIdlType.defined(name: 'Recursive');
      for (final type in const [
        recursive,
        ProgramIdlType.unknown('custom'),
        ProgramIdlType.vec(ProgramIdlType.tuple([])),
        ProgramIdlType.primitive('bool'),
      ]) {
        final document =
            idl([
              ProgramIdlInstruction.anchor(
                name: 'test',
                discriminator: const ProgramIdlDiscriminator([1]),
                args: [ProgramIdlField(name: 'item', type: type)],
              ),
            ]).copyWith(
              types: const [
                ProgramIdlTypeDef(name: 'Recursive', type: recursive),
              ],
            );
        final result = call([1, 255, 255, 255, 255]).decode(document)!;
        expect(result.definition.name, 'test');
        expect(result.arguments, isNull);
      }
    },
  );

  test('matches the complete Anchor prefix and rejects ambiguous matches', () {
    const write = ProgramIdlInstruction.anchor(
      name: 'write',
      discriminator: ProgramIdlDiscriminator([5, 2]),
    );
    final document = idl(const [
      write,
      ProgramIdlInstruction.anchor(name: 'unknown'),
    ]);
    expect(
      call([5, 2, 7]).resolveName(programId: program, idl: document),
      'write',
    );
    expect(call([5]).resolveName(programId: program, idl: document), isNull);
    expect(call([5, 1]).resolveName(programId: program, idl: document), isNull);
    final ambiguous = idl(const [
      write,
      ProgramIdlInstruction.anchor(
        name: 'other',
        discriminator: ProgramIdlDiscriminator([5]),
      ),
    ]);
    expect(
      call([5, 2]).resolveName(programId: program, idl: ambiguous),
      isNull,
    );
  });

  test('requires every Codama size, field and constant rule to match', () {
    final document = idl(const [
      ProgramIdlInstruction.codama(
        name: 'deposit',
        arguments: [
          ProgramIdlField(
            name: 'tag',
            type: ProgramIdlType.number(format: 'u16', endian: 'le'),
            defaultValue: ProgramIdlValue.number(258),
          ),
        ],
        discriminators: [
          ProgramIdlDiscriminatorRule.size(3),
          ProgramIdlDiscriminatorRule.field(name: 'tag', offset: 1),
          ProgramIdlDiscriminatorRule.constant(
            offset: 0,
            constant: ProgramIdlValue.constant(
              type: ProgramIdlType.number(format: 'u8', endian: 'le'),
              value: ProgramIdlValue.number(7),
            ),
          ),
        ],
      ),
    ]);
    expect(
      call([7, 2, 1]).resolveName(programId: program, idl: document),
      'deposit',
    );
    for (final data in [
      [7, 1, 2],
      [7, 2, 1, 0],
      [0, 2, 1],
    ]) {
      expect(call(data).resolveName(programId: program, idl: document), isNull);
    }
  });

  test('does not guess names for unknown or malformed discriminators', () {
    final document = idl(const [
      ProgramIdlInstruction.codama(name: 'empty'),
      ProgramIdlInstruction.codama(
        name: 'unknown',
        discriminators: [ProgramIdlDiscriminatorRule.unknown('custom')],
      ),
      ProgramIdlInstruction.codama(
        name: 'invalid',
        discriminators: [
          ProgramIdlDiscriminatorRule.constant(
            offset: 0,
            constant: ProgramIdlValue.bytes(data: '!', encoding: 'base58'),
          ),
        ],
      ),
    ]);
    expect(call([1]).resolveName(programId: program, idl: document), isNull);
  });

  test('only uses standard wire tags for their specific programs', () {
    final memo = AccountAddress.fromBase58(
      'MemoSq4gqABAXKb96qnH8TysNcWxMyWCqXgDLGmfcHr',
    );
    expect(call('Hello'.codeUnits).resolveName(programId: memo), 'Memo');
    final budget = AccountAddress.fromBase58(
      'ComputeBudget111111111111111111111111111111',
    );
    expect(
      call([2, 0, 0, 0]).resolveName(programId: SystemAccount.programId),
      'Transfer',
    );
    expect(call([2]).resolveName(programId: SystemAccount.programId), isNull);
    expect(call([2]).resolveName(programId: budget), 'SetComputeUnitLimit');
    for (final token in TokenProgram.values) {
      expect(
        call([12]).resolveName(programId: token.address),
        'TransferChecked',
      );
      expect(call([]).resolveName(programId: token.address), isNull);
    }
    expect(call([12]).resolveName(programId: program), isNull);
    expect(call([255]).resolveName(programId: budget), isNull);
  });
}
