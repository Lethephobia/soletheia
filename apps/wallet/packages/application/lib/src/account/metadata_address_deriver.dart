import '../program/pmp_seed.dart';
import '../token/mint_account_address.dart';
import 'account_address.dart';

abstract interface class MetadataAddressDeriver {
  Future<AccountAddress> deriveMetaplexMetadata(
    MintAccountAddress mint, {
    bool edition = false,
  });

  Future<AccountAddress> derivePmpRecord(
    AccountAddress program,
    PmpSeed seed, {
    AccountAddress? authority,
  });

  Future<AccountAddress> deriveAnchorIdl(AccountAddress program);
}
