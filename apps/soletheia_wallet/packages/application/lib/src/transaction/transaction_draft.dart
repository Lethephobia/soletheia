import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'instruction_draft.dart';
import 'transaction_config_draft.dart';

part 'transaction_draft.freezed.dart';

/// A fee payer, ordered instructions and the requested message settings.
@freezed
final class TransactionDraft with _$TransactionDraft {
  TransactionDraft({
    required this.feePayer,
    List<InstructionDraft> instructions = const [],
    TransactionConfigDraft? config,
  }) : instructions = List.unmodifiable(instructions),
       config = config ?? const TransactionConfigDraft();

  final AccountAddress feePayer;
  final List<InstructionDraft> instructions;
  final TransactionConfigDraft config;
}
