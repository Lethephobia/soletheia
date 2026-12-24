import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_file_mime_type.dart';
import 'nft_hash.dart';
import 'nft_inscription_encoding.dart';
import 'nft_inscription_order.dart';
import 'nft_inscription_size.dart';

part 'nft_inscription.freezed.dart';

@Freezed(copyWith: false)
sealed class NftInscription with _$NftInscription {
  const factory NftInscription({
    NftInscriptionOrder? order,
    NftInscriptionSize? size,
    TokenFileMimeType? contentType,
    NftInscriptionEncoding? encoding,
    NftHash? validationHash,
    AccountAddress? inscriptionDataAccount,
  }) = _NftInscription;
}
