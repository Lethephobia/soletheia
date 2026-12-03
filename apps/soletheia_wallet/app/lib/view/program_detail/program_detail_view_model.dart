import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import '../../program.dart';
import 'program_detail_view_state.dart';

part 'program_detail_view_model.g.dart';

@riverpod
class ProgramDetailViewModel extends _$ProgramDetailViewModel {
  @override
  ProgramDetailViewState build(String programId) {
    return ProgramDetailViewState(
      account: ref.watch(accountProvider(programId)),
      metadata: ref.watch(programMetadataProvider(programId)),
    );
  }

  void retryAccount() => ref.invalidate(accountProvider(programId));

  void retryMetadata() => ref.invalidate(programMetadataProvider(programId));
}
