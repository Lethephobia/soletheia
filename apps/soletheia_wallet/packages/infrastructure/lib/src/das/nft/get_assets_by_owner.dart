import 'package:application/account.dart';
import 'package:application/nft.dart';

import '../../json_rpc/json_rpc_exception.dart';
import '../../json_rpc/json_rpc_method.dart';
import 'das_nft_decoder.dart';
import 'das_nft_options.dart';

class GetAssetsByOwner
    extends JsonRpcMethod<({List<Nft> assets, bool hasMore})> {
  const GetAssetsByOwner(
    this.owner,
    this.page, {
    required this.options,
  }) : super('getAssetsByOwner');

  static const _limit = 1000;
  final AccountAddress owner;
  final int page;
  final DasNftOptions options;

  @override
  Map<String, Object?> get namedParams {
    return {
      'ownerAddress': owner.toBase58(),
      'page': page,
      'limit': _limit,
      if (options != DasNftOptions.none)
        'options': {
          'showCollectionMetadata': true,
          if (options == DasNftOptions.full) ...{
            'showUnverifiedCollections': true,
            'showInscription': true,
          },
        },
      'sortBy': {'sortBy': 'id', 'sortDirection': 'asc'},
    };
  }

  @override
  ({List<Nft> assets, bool hasMore}) decodeResult(Object? json) {
    if (json
        case {
          'items': final List<Object?> items,
          'page': final int receivedPage,
          'limit': final int limit,
        }
        when receivedPage == page && limit > 0 && items.length <= limit) {
      final decoder = DasNftDecoder(owner);
      return (
        assets: [for (final item in items) ?decoder.decode(item)],
        hasMore: items.length == limit,
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
