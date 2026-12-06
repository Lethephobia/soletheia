import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/account.dart';
import 'program_metadata.dart';
import 'program_security_txt.dart';

part 'program_display_info.g.dart';

@riverpod
ProgramDisplayInfo programDisplayInfo(Ref ref, String programId) {
  final result = ref.watch(accountProvider(programId));
  final account = result.isReloading ? null : result.value;
  final published = ref.watch(programMetadataProvider(programId));
  final metadata = published.isReloading ? null : published.value;
  final program = account is ProgramAccountVariant ? account.value : null;
  if (program case BuiltinProgramAccount(:final name)) {
    return ProgramDisplayInfo(
      name: name ?? metadata?.name,
      description: metadata?.description,
      logo: metadata?.logo,
    );
  }
  ProgramSecurityTxt? embedded;
  if (program is DeployedProgramAccount &&
      !published.isLoading &&
      (metadata?.name == null || metadata?.description == null)) {
    embedded = ref.watch(programSecurityTxtProvider(program)).asData?.value;
  }
  return ProgramDisplayInfo(
    name: metadata?.name ?? embedded?.name,
    description: metadata?.description ?? embedded?.description,
    logo: metadata?.logo,
  );
}
