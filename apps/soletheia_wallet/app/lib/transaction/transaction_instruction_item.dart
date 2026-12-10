import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_instruction_item.freezed.dart';

@freezed
abstract class TransactionInstructionItem with _$TransactionInstructionItem {
  const TransactionInstructionItem._();

  const factory TransactionInstructionItem({
    required List<int> callPath,
    ComputeUnits? computeUnitsConsumed,
    required int? innerIndex,
    required AccountAddress programId,
    required ProgramDisplayInfo program,
    required String? instructionName,
    required TransactionInstruction instruction,
    required ProgramIdl? idl,
  }) = _TransactionInstructionItem;

  ProgramName? get programName => program.name ?? idl?.name;

  int get index => callPath.first;

  String get displayIndex => callPath.join('.');

  // Routes identify calls by their stable RPC execution order.
  String get position => innerIndex == null ? '$index' : '$index.$innerIndex';
}
