import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_seed.dart';

part 'program_idl_pda.freezed.dart';

@Freezed(copyWith: false)
sealed class ProgramIdlPda with _$ProgramIdlPda {
  const factory ProgramIdlPda({
    required List<ProgramIdlSeed> seeds,
    ProgramIdlSeed? program,
  }) = _ProgramIdlPda;
}
