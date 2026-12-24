import '../account/account_address.dart';
import 'nft.dart';
import 'nft_transfer_resolution.dart';

abstract interface class NftTransferResolver {
  /// Resolves the owner's transfer source from the current NFT snapshot.
  NftTransferResolution resolve(Nft nft, {required AccountAddress owner});
}
