import '../network/cluster.dart';
import 'mint_account.dart';
import 'mint_account_address.dart';
import 'token_display_info.dart';

abstract interface class TokenDisplayInfoResolver {
  /// Returns one entry per mint, including partial or empty display information.
  Future<Map<MintAccountAddress, TokenDisplayInfo>> resolveMany(
    Cluster cluster,
    Iterable<MintAccount> mints,
  );
}
