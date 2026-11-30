import '../account/account_address.dart';
import 'nft.dart';

abstract interface class NftReader {
  /// Emits the owner's complete NFT list initially, on change, and after recovery.
  ///
  /// An empty list means the owner holds no NFTs. A read failure is a stream error.
  Stream<List<Nft>> watchByOwner(AccountAddress owner);
}
