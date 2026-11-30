import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';

import '../../json_rpc/json_rpc_exception.dart';
import '../../json_rpc/json_rpc_method.dart';

class GetAssetsByOwner
    extends JsonRpcMethod<({List<Nft> assets, bool hasMore})> {
  const GetAssetsByOwner(this.owner, this.page) : super('getAssetsByOwner');

  static const _limit = 1000;
  final String owner;
  final int page;

  @override
  Map<String, Object?> get namedParams {
    return {
      'ownerAddress': owner,
      'page': page,
      'limit': _limit,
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
      return (
        assets: [for (final item in items) ?_decodeAsset(item)],
        hasMore: items.length == limit,
      );
    }
    throw const JsonRpcInvalidResponse();
  }

  Nft? _decodeAsset(Object? item) {
    if (item is! Map<String, dynamic> || item['interface'] is! String) {
      throw const JsonRpcInvalidResponse();
    }
    if (item['burnt'] == true) return null;
    if (item case {
      'interface': final String interface,
      'ownership': {'owner': final String address},
      'id': final String id,
    }) {
      if (address != owner) return null;
      final content = item['content'];
      final metadata = content is Map ? content['metadata'] : null;
      final fields = metadata is Map<String, dynamic>
          ? metadata
          : const <String, dynamic>{};
      final standard = _decodeStandard(
        interface,
        item['compression'],
        fields['token_standard'],
      );
      if (standard == null) return null;
      final name = _text(fields['name']);
      final symbol = _text(fields['symbol']);
      final description = _text(fields['description']);
      final jsonUri = content is Map ? _text(content['json_uri']) : null;
      return Nft(
        id: NftAssetId(_parseAddress(id)),
        standard: standard,
        name: name == null ? null : TokenName(name),
        symbol: symbol == null ? null : TokenSymbol(symbol),
        description: description == null ? null : TokenDescription(description),
        imageUri: _imageUri(content),
        metadataUri: jsonUri == null
            ? null
            : TokenMetadataUri.tryParse(jsonUri),
      );
    }
    throw const JsonRpcInvalidResponse();
  }

  static NftStandard? _decodeStandard(
    String interface,
    Object? compression,
    Object? tokenStandard,
  ) {
    switch (interface) {
      case 'MplCoreAsset':
        return const NftStandard.core();
      case 'MplBubblegumV2':
        return _decodeBubblegum(compression);
      case 'V1_NFT':
      case 'V2_NFT':
      case 'V1_PRINT':
      case 'LEGACY_NFT':
      case 'ProgrammableNFT':
        return switch (compression) {
          {'compressed': true} => _decodeBubblegum(compression),
          {'compressed': false} ||
          null => _decodeTokenMetadata(interface, tokenStandard),
          _ => throw const JsonRpcInvalidResponse(),
        };
      default:
        return null;
    }
  }

  static NftStandard? _decodeTokenMetadata(
    String interface,
    Object? tokenStandard,
  ) {
    if (tokenStandard == 'Fungible' || tokenStandard == 'FungibleAsset') {
      return null;
    }
    final kind = switch ((tokenStandard, interface)) {
      ('NonFungible', _) => TokenMetadataNftKind.nonFungible,
      ('NonFungibleEdition', _) ||
      (null, 'V1_PRINT') => TokenMetadataNftKind.nonFungibleEdition,
      ('ProgrammableNonFungible', _) ||
      (null, 'ProgrammableNFT') => TokenMetadataNftKind.programmableNonFungible,
      ('ProgrammableNonFungibleEdition', _) =>
        TokenMetadataNftKind.programmableNonFungibleEdition,
      _ => null,
    };
    return NftStandard.tokenMetadata(kind: kind);
  }

  static NftStandard _decodeBubblegum(Object? compression) {
    if (compression
        case {
          'compressed': true,
          'tree': final String tree,
          'leaf_id': final int index,
        }
        when index >= 0) {
      return NftStandard.bubblegum(
        merkleTreeAddress: _parseAddress(tree),
        leafIndex: index,
      );
    }
    throw const JsonRpcInvalidResponse();
  }

  static AccountAddress _parseAddress(String value) {
    if (value.length < 32 || value.length > 44) {
      throw const JsonRpcInvalidResponse();
    }
    try {
      return AccountAddress.fromBase58(value);
    } on AccountAddressException {
      throw const JsonRpcInvalidResponse();
    } on ArgumentError {
      throw const JsonRpcInvalidResponse();
    }
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  static TokenImageUri? _imageUri(Object? content) {
    if (content is! Map) return null;
    if (content['links'] case {'image': final String image}) {
      final uri = _absoluteUri(image);
      if (uri != null) return TokenImageUri(uri);
    }
    if (content['files'] case final List files) {
      for (final file in files) {
        if (file case {'mime': final String mime, 'uri': final String value}
            when mime.startsWith('image/')) {
          final uri = _absoluteUri(value);
          if (uri != null) return TokenImageUri(uri);
        }
      }
    }
    return null;
  }

  static Uri? _absoluteUri(Object? value) {
    final text = _text(value);
    final uri = text == null ? null : Uri.tryParse(text);
    return uri != null && uri.hasScheme ? uri : null;
  }
}
