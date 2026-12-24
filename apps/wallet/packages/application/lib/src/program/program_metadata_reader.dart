import '../account/account_address.dart';
import 'program_metadata.dart';

abstract interface class ProgramMetadataReader {
  /// Watches canonical PMP security records. Unpublished records are omitted.
  Stream<Map<AccountAddress, ProgramMetadata>> watchMany(
    Set<AccountAddress> programs,
  );
}
