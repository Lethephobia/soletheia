import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'program_idl_pda.dart';
import 'program_idl_type.dart';

part 'program_idl_value.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlValue with _$ProgramIdlValue {
  const factory ProgramIdlValue.number(num number) = NumberIdlValue;

  const factory ProgramIdlValue.string(String string) = StringIdlValue;

  const factory ProgramIdlValue.boolean(bool boolean) = BooleanIdlValue;

  const factory ProgramIdlValue.bytes({
    required String data,
    required String encoding,
  }) = BytesIdlValue;

  const factory ProgramIdlValue.publicKey(AccountAddress publicKey) =
      PublicKeyIdlValue;

  const factory ProgramIdlValue.constant({
    required ProgramIdlType type,
    required ProgramIdlValue value,
  }) = ConstantIdlValue;

  const factory ProgramIdlValue.pda({
    required String name,
    String? program,
    ProgramIdlPda? definition,
    @Default({}) Map<String, ProgramIdlValue> seeds,
    ProgramIdlValue? programId,
  }) = PdaIdlValue;

  const factory ProgramIdlValue.programId() = ProgramIdIdlValue;

  const factory ProgramIdlValue.argument(String name) = ArgumentIdlValue;

  const factory ProgramIdlValue.account(String name) = AccountIdlValue;

  const factory ProgramIdlValue.accountField({
    required String account,
    String? path,
  }) = AccountFieldIdlValue;

  const factory ProgramIdlValue.injected(String key) = InjectedIdlValue;

  const factory ProgramIdlValue.identity() = IdentityIdlValue;

  const factory ProgramIdlValue.payer() = PayerIdlValue;

  const factory ProgramIdlValue.none() = NoneIdlValue;

  const factory ProgramIdlValue.array(List<ProgramIdlValue> items) =
      ArrayIdlValue;

  const factory ProgramIdlValue.unknown(String kind) = UnknownIdlValue;
}
