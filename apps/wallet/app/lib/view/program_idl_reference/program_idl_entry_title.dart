import 'package:application/program.dart';

String programIdlEntryTitle(ProgramIdlEntry entry) {
  if (entry case IdlInstructionEntry(
    value: CodamaIdlInstruction(:final parents),
  )) {
    return [...parents, entry.name].join(' › ');
  }
  return entry.name;
}
