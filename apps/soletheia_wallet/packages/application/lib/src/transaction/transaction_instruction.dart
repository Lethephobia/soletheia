import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../program/program_idl.dart';
import '../program/program_idl_instruction.dart';
import '../program/program_idl_instruction_account.dart';
import '../program/program_idl_instruction_matcher.dart';
import 'decoded_instruction.dart';
import 'decoded_instruction_account.dart';
import 'instruction_argument_decoder.dart';
import 'instruction_data.dart';
import 'instruction_stack_height.dart';
import 'standard_instruction_name.dart';
import 'transaction_account_index.dart';

part 'transaction_instruction.freezed.dart';

/// Account indices preserve the order and repeated arguments of the call.
@Freezed(copyWith: false)
sealed class TransactionInstruction with _$TransactionInstruction {
  const TransactionInstruction._();

  const factory TransactionInstruction({
    required TransactionAccountIndex programIdIndex,
    required List<TransactionAccountIndex> accounts,
    required InstructionData data,
    InstructionStackHeight? stackHeight,
  }) = _TransactionInstruction;

  DecodedInstruction? decode(ProgramIdl idl) {
    final definition = ProgramIdlInstructionMatcher(data.bytes)
        .match(idl.instructions);
    if (definition == null) return null;
    return DecodedInstruction(
      definition: definition,
      accounts: _decodeAccounts(definition),
      arguments: InstructionArgumentDecoder(
        data.bytes,
        idl.types,
      ).decode(definition),
    );
  }

  List<DecodedInstructionAccount>? _decodeAccounts(
    ProgramIdlInstruction definition,
  ) {
    var fields = definition.accounts;
    if (definition case CodamaIdlInstruction(
      optionalAccountStrategy: 'omitted',
      :final remainingAccounts,
    )) {
      final requiredFields = fields
          .where(
            (field) =>
                field is! CodamaIdlInstructionAccount || !field.isOptional,
          )
          .toList();
      if (accounts.length == requiredFields.length) {
        fields = requiredFields;
      } else if (requiredFields.length < fields.length &&
          (accounts.length < fields.length || remainingAccounts.isNotEmpty)) {
        // Omitted accounts shift later positions. Extra accounts can mask a gap.
        return null;
      }
    }
    final roles = _flattenAccounts(fields).toList();
    return roles.length <= accounts.length ? roles : null;
  }

  Iterable<DecodedInstructionAccount> _flattenAccounts(
    List<ProgramIdlInstructionAccount> fields, [
    String prefix = '',
  ]) sync* {
    for (final field in fields) {
      final name = '$prefix${field.name}';
      switch (field) {
        case AnchorIdlInstructionAccounts(:final accounts):
          yield* _flattenAccounts(accounts, '$name.');
        case AnchorIdlInstructionAccount(:final docs) ||
            CodamaIdlInstructionAccount(:final docs):
          yield DecodedInstructionAccount(name: name, docs: docs);
      }
    }
  }

  String? resolveName({required AccountAddress programId, ProgramIdl? idl}) {
    final definition = idl == null
        ? null
        : ProgramIdlInstructionMatcher(data.bytes).match(idl.instructions);
    return definition?.name ??
        StandardInstructionName.lookup(programId, data.bytes);
  }
}
