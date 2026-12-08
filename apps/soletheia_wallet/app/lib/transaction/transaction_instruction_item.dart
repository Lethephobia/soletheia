import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_instruction_item.freezed.dart';

@freezed
abstract class TransactionInstructionItem with _$TransactionInstructionItem {
  const TransactionInstructionItem._();

  const factory TransactionInstructionItem({
    required int index,
    required int? innerIndex,
    required AccountAddress programId,
    required ProgramName? programName,
    required String? instructionName,
    required TransactionInstruction instruction,
    required ProgramIdl? idl,
  }) = _TransactionInstructionItem;

  String get position => innerIndex == null ? '$index' : '$index.$innerIndex';
}
