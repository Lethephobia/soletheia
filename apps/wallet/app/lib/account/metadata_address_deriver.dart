import 'package:application/account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'metadata_address_deriver.g.dart';

@riverpod
MetadataAddressDeriver metadataAddressDeriver(Ref ref) {
  return const RustMetadataAddressDeriver();
}
