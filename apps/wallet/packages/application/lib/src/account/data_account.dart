import 'package:freezed_annotation/freezed_annotation.dart';

import '../nft/mpl_core_asset_account.dart';
import '../token/lamports.dart';
import '../token/mint_account.dart';
import '../token/token_account.dart';
import '../token/token_metadata_account.dart';
import '../token/token_multisig_account.dart';
import 'account_address.dart';
import 'account_data.dart';
import 'account_payload.dart';
import 'other_data_account.dart';

part 'data_account.freezed.dart';

/// Non-executable account owned by a program other than the System Program.
@freezed
sealed class DataAccount extends AccountPayload with _$DataAccount {
  const DataAccount._();

  const factory DataAccount.mint(MintAccount value) = MintAccountVariant;

  const factory DataAccount.token(TokenAccount value) = TokenAccountVariant;

  const factory DataAccount.tokenMultisig(TokenMultisigAccount value) =
      TokenMultisigAccountVariant;

  const factory DataAccount.metadata(TokenMetadataAccount value) =
      TokenMetadataAccountVariant;

  const factory DataAccount.mplCoreAsset(MplCoreAssetAccount value) =
      MplCoreAssetAccountVariant;

  const factory DataAccount.other(OtherDataAccount value) =
      OtherDataAccountVariant;

  @override
  AccountAddress get accountAddress => value.accountAddress;

  @override
  AccountAddress get ownerProgram => value.ownerProgram;

  @override
  Lamports get lamports => value.lamports;

  @override
  AccountData get data => value.data;
}
