import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import '../token/lamports.dart';
import '../token/token_metadata_uri.dart';
import '../token/token_name.dart';
import 'mpl_core_asset_sequence.dart';
import 'mpl_core_update_authority.dart';
import 'nft_asset_id.dart';
import 'nft_standard.dart';

part 'mpl_core_asset_account.freezed.dart';

/// On-chain BaseAssetV1 fields. The full account data retains any plugins.
@freezed
sealed class MplCoreAssetAccount extends AccountPayload
    with _$MplCoreAssetAccount {
  const MplCoreAssetAccount._();

  const factory MplCoreAssetAccount({
    required NftAssetId address,
    required Lamports lamports,
    required AccountData data,
    required AccountAddress owner,
    required MplCoreUpdateAuthority updateAuthority,
    required TokenName name,
    TokenMetadataUri? uri,
    MplCoreAssetSequence? seq,
  }) = _MplCoreAssetAccount;

  @override
  AccountAddress get accountAddress => address.value;

  @override
  AccountAddress get ownerProgram => NftStandard.coreProgram;
}
