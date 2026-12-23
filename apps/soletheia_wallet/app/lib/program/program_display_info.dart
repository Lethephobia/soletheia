import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/account.dart';
import 'program_idl_view_model.dart';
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
  final registered = program is BuiltinProgramAccount ? program.name : null;
  final publishedName = metadata?.name?.value.trim();
  ProgramSecurityTxt? embedded;
  if (program is DeployedProgramAccount &&
      !published.isLoading &&
      (publishedName == null ||
          publishedName.isEmpty ||
          metadata?.description == null)) {
    embedded = ref.watch(programSecurityTxtProvider(program)).asData?.value;
  }
  var name = [
    registered?.value.trim(),
    publishedName,
    embedded?.name?.value.trim(),
  ].nonNulls.where((value) => value.isNotEmpty).firstOrNull;
  if (name == null && !published.isLoading) {
    final idl = ref.watch(programIdlViewModelProvider(programId));
    if (!idl.isReloading) name = idl.value?.name?.value.trim();
  }
  return ProgramDisplayInfo(
    name: name == null || name.isEmpty ? null : ProgramName(name),
    description: metadata?.description ?? embedded?.description,
    logo: metadata?.logo,
  );
}
