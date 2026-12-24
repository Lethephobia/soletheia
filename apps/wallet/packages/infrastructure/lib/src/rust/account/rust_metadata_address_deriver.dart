import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';

import '../../rust_bridge/api/account/derive_anchor_idl_address.dart' as rust;
import '../../rust_bridge/api/account/derive_metaplex_metadata_address.dart'
    as rust;
import '../../rust_bridge/api/account/derive_pmp_record_address.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/account/metadata_address_deriver_error.dart'
    as rust;
import '../../rust_bridge/application/token/mint_account_address.dart' as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustMetadataAddressDeriver implements MetadataAddressDeriver {
  const RustMetadataAddressDeriver();

  @override
  Future<AccountAddress> deriveMetaplexMetadata(
    MintAccountAddress mint, {
    bool edition = false,
  }) async {
    try {
      final address = await rust.deriveMetaplexMetadataAddress(
        mint: rust.MintAccountAddress(
          value: rust.AccountAddress(value: rust.U8Array32(mint.value.bytes)),
        ),
        edition: edition,
      );
      return AccountAddress(address.value.inner);
    } on rust.MetadataAddressDeriverError catch (error) {
      throw _exception(error);
    }
  }

  @override
  Future<AccountAddress> derivePmpRecord(
    AccountAddress program,
    PmpSeed seed, {
    AccountAddress? authority,
  }) async {
    try {
      final address = await rust.derivePmpRecordAddress(
        program: rust.AccountAddress(value: rust.U8Array32(program.bytes)),
        seed: rust.U8Array16(seed.bytes),
        authority: authority == null
            ? null
            : rust.AccountAddress(value: rust.U8Array32(authority.bytes)),
      );
      return AccountAddress(address.value.inner);
    } on rust.MetadataAddressDeriverError catch (error) {
      throw _exception(error);
    }
  }

  @override
  Future<AccountAddress> deriveAnchorIdl(AccountAddress program) async {
    try {
      final address = await rust.deriveAnchorIdlAddress(
        program: rust.AccountAddress(value: rust.U8Array32(program.bytes)),
      );
      return AccountAddress(address.value.inner);
    } on rust.MetadataAddressDeriverError catch (error) {
      throw _exception(error);
    }
  }

  static MetadataAddressDeriverException _exception(
    rust.MetadataAddressDeriverError error,
  ) {
    return switch (error) {
      rust.MetadataAddressDeriverError.noProgramAddress =>
        const MetadataProgramAddressNotFound(),
      rust.MetadataAddressDeriverError.invalidIdlOwner =>
        const InvalidAnchorIdlOwner(),
    };
  }
}
