import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_data.dart';
import '../account/account_payload.dart';
import 'lamports.dart';
import 'mint_account_address.dart';
import 'token_metadata.dart';

part 'token_metadata_account.freezed.dart';

@freezed
sealed class TokenMetadataAccount extends AccountPayload
    with _$TokenMetadataAccount {
  const TokenMetadataAccount._();

  const factory TokenMetadataAccount({
    required MintAccountAddress mint,
    required TokenMetadata metadata,
    required Lamports lamports,
    required AccountData data,
  }) = _TokenMetadataAccount;

  @override
  AccountAddress get accountAddress => metadata.source.address;

  @override
  AccountAddress get ownerProgram => metadata.source.owner;
}
