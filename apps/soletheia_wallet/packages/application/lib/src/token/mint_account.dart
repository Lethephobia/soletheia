import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import 'lamports.dart';
import 'mint_account_address.dart';
import 'mint_extension.dart';
import 'mint_extension_type.dart';
import 'token_amount.dart';
import 'token_decimals.dart';
import 'token_metadata.dart';
import 'token_program.dart';

part 'mint_account.freezed.dart';

@freezed
sealed class MintAccount extends AccountPayload with _$MintAccount {
  const MintAccount._();

  const factory MintAccount({
    required Lamports lamports,
    required AccountData data,
    required MintAccountAddress address,
    required TokenProgram program,
    required TokenDecimals decimals,
    required TokenAmount supply,
    AccountAddress? mintAuthority,
    AccountAddress? freezeAuthority,
    @Default([]) List<MintExtension> extensions,
    @Default(false) bool isMetaplexNft,
    TokenMetadata? metadata,
  }) = _MintAccount;

  @override
  AccountAddress get accountAddress => address.value;

  @override
  AccountAddress get ownerProgram => program.address;

  KnownMintExtension? extensionOf(MintExtensionType type) {
    for (final extension in extensions.whereType<KnownMintExtension>()) {
      if (extension.type == type) return extension;
    }
    return null;
  }

  bool get hasTokenMetadataExtension {
    return extensionOf(MintExtensionType.tokenMetadata) != null;
  }

  bool get isToken2022Nft {
    return program == TokenProgram.token2022 &&
        hasTokenMetadataExtension &&
        decimals.value == 0 &&
        supply.value == BigInt.one &&
        mintAuthority == null;
  }

  bool get isNonFungible => isMetaplexNft || isToken2022Nft;
}
