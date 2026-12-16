import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final idl = ProgramIdl(
    address: AccountAddress(Uint8List(32)),
    authority: null,
    source: ProgramIdlSource.canonicalPmp,
    json: const ProgramIdlJson('{}'),
    instructions: const [ProgramIdlInstruction.anchor(name: 'Mint')],
    accounts: const [ProgramIdlAccount.anchor(name: 'Mint')],
    types: const [
      ProgramIdlTypeDef(name: 'Mint', type: ProgramIdlType.struct([])),
    ],
    events: const [ProgramIdlEvent.anchor(name: 'Mint')],
    errors: const [ProgramIdlErrorCode(name: 'Mint', code: 6000)],
  );

  test('resolves same-named definitions by category and errors by code', () {
    const nameId = ProgramIdlEntryId('Mint');
    const codeId = ProgramIdlEntryId('6000');
    final entries = {
      ProgramIdlCategory.instructions: IdlInstructionEntry(
        idl.instructions.single,
      ),
      ProgramIdlCategory.accounts: IdlAccountEntry(idl.accounts.single),
      ProgramIdlCategory.types: IdlTypeEntry(idl.types.single),
      ProgramIdlCategory.events: IdlEventEntry(idl.events.single),
      ProgramIdlCategory.errors: IdlErrorEntry(idl.errors.single),
    };
    for (final category in ProgramIdlCategory.values) {
      final entry = idl.entries(category).single;
      final id = category == ProgramIdlCategory.errors ? codeId : nameId;
      expect(entry, entries[category]);
      expect(entry.id, id);
      expect(entry.category, category);
      expect(entry.name, 'Mint');
      expect(idl.findEntry(category, id), entry);
    }
    expect(idl.findEntry(ProgramIdlCategory.errors, nameId), isNull);
    expect(idl.findEntry(ProgramIdlCategory.accounts, codeId), isNull);
  });

  test('preserves delimiters in individual instruction names', () {
    const root = ProgramIdlInstruction.codama(name: 'first/write');
    const child = ProgramIdlInstruction.codama(
      name: 'write',
      parents: ['first'],
    );
    expect(root.id, isNot(child.id));
    expect(root.id.instructionPath, ['first/write']);
    expect(child.id.instructionPath, ['first', 'write']);
    expect(child.id, const ProgramIdlEntryId('first/write'));
  });
}
