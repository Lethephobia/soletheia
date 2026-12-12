import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'instruction_draft.dart';

part 'transaction_draft.freezed.dart';

/// A fee payer and the instructions to execute in their specified order.
@freezed
final class TransactionDraft with _$TransactionDraft {
  TransactionDraft({
    required this.feePayer,
    List<InstructionDraft> instructions = const [],
  }) : instructions = List.unmodifiable(instructions);

  final AccountAddress feePayer;
  final List<InstructionDraft> instructions;
}
