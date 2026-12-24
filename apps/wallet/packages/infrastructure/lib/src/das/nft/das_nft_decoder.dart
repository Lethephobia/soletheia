import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';

import '../../json_rpc/json_rpc_exception.dart';

class DasNftDecoder {
  DasNftDecoder(this._owner) : _ownerAddress = _owner.toBase58();

  final AccountAddress _owner;
  final String _ownerAddress;

  Nft? decode(Object? item) {
    if (item is! Map<String, Object?> || item['interface'] is! String) {
      throw const JsonRpcInvalidResponse();
    }
    if (item['burnt'] == true) return null;
    final ownership = _map(item['ownership']);
    final id = item['id'];
    if (ownership['owner'] is! String || id is! String) {
      throw const JsonRpcInvalidResponse();
    }
    if (ownership['owner'] != _ownerAddress) return null;
    final content = _map(item['content']);
    final metadata = _map(content['metadata']);
    final interface = switch (item['interface']) {
      'V1_NFT' => NftInterface.v1Nft,
      'V2_NFT' => NftInterface.v2Nft,
      'V1_PRINT' => NftInterface.v1Print,
      'LEGACY_NFT' => NftInterface.legacyNft,
      'ProgrammableNFT' => NftInterface.programmableNft,
      'MplCoreAsset' => NftInterface.mplCoreAsset,
      'MplBubblegumV2' => NftInterface.mplBubblegumV2,
      _ => null,
    };
    if (interface == null) return null;
    final standard = _decodeStandard(
      interface,
      item,
      metadata['token_standard'],
    );
    if (standard == null) return null;
    final files = _objects(content['files']).map(_file).toList();
    final links = content['links'];
    final linkFields = links is List
        ? {for (final fields in _objects(links)) ...fields}
        : _map(links);
    final image =
        _absoluteUri(linkFields['image']) ??
        _absoluteUri(metadata['image']) ??
        _firstImage(files);
    final external =
        _text(linkFields['external_url']) ?? _text(metadata['external_url']);
    final animation =
        _absoluteUri(linkFields['animation_url']) ??
        _absoluteUri(metadata['animation_url']);
    final uri = _text(content['json_uri']);
    final tokenInfo = standard is TokenMetadataNftStandard
        ? standard.tokenInfo
        : null;
    return Nft(
      id: NftAssetId(_parseAddress(id)),
      standard: standard,
      interface: interface,
      schema: _string(content[r'$schema'], TokenMetadataUri.tryParse),
      ownership: NftOwnership(
        owner: _owner,
        ownershipModel: _enum(
          NftOwnershipModel.values,
          ownership['ownership_model'],
        ),
        frozen: _bool(ownership['frozen']),
        nonTransferable: _bool(ownership['non_transferable']),
        delegated: _bool(ownership['delegated']),
        delegate: _address(ownership['delegate']),
      ),
      name: _string(metadata['name'], TokenName.new),
      symbol: _string(metadata['symbol'], TokenSymbol.new) ?? tokenInfo?.symbol,
      description: _string(metadata['description'], TokenDescription.new),
      image: image == null ? null : TokenImageUri(image),
      animationUrl: animation == null ? null : TokenAnimationUri(animation),
      externalUrl: external == null
          ? null
          : TokenExternalUri.tryParse(external),
      uri: uri == null ? null : TokenMetadataUri.tryParse(uri),
      attributes: [
        for (final attribute in _objects(metadata['attributes']))
          ?_attribute(attribute),
      ],
      files: files,
      grouping: [
        for (final group in _objects(item['grouping'])) ?_group(group),
      ],
      authorities: [
        for (final authority in _objects(item['authorities']))
          ?_authority(authority),
      ],
      creators: _creators(item['creators']),
      royalty: _decodeObject(item['royalty'], _royalty),
      uses: _decodeObject(item['uses'], _uses),
      mutable: _bool(item['mutable']),
      burnt: _bool(item['burnt']),
      inscription: _decodeObject(item['inscription'], _inscription),
      spl20: _decodeObject(item['spl20'], _spl20),
      lastIndexedSlot: _count(item['last_indexed_slot'], Slot.new),
      // Keep provider-specific fields and original attribute types intact.
      assetData: NftProperties(item),
    );
  }

  static NftStandard _core(Map<String, Object?> item) {
    return NftStandard.core(
      compression: _decodeObject(item['compression'], _compression),
      mplCoreInfo: _decodeObject(item['mpl_core_info'], (info) {
        return NftCoreInfo(
          numMinted: _count(info['num_minted'], NftCollectionSize.new),
          currentSize: _count(info['current_size'], NftCollectionSize.new),
          pluginsJsonVersion: _count(
            info['plugins_json_version'],
            NftPluginsJsonVersion.new,
          ),
        );
      }),
      plugins: _decodeObject(item['plugins'], NftProperties.new),
      externalPlugins: _plugins(item['external_plugins']),
      unknownPlugins: _plugins(item['unknown_plugins']),
      unknownExternalPlugins: _plugins(item['unknown_external_plugins']),
      isAgent: _bool(item['is_agent']),
      agentToken: _address(item['agent_token']),
      assetSigner: _address(item['asset_signer']),
    );
  }

  static List<NftProperties> _plugins(Object? value) {
    return _objects(value).map(NftProperties.new).toList();
  }

  static NftAuthority? _authority(Map<String, Object?> fields) {
    final address = _address(fields['address']);
    if (address == null) return null;
    final scopes = fields['scopes'];
    return NftAuthority(
      address: address,
      scopes: [
        if (scopes is List)
          for (final scope in scopes) ?_enum(NftAuthorityScope.values, scope),
      ],
    );
  }

  static List<NftCreator> _creators(Object? value) {
    return [
      for (final creator in _objects(value))
        if (_address(creator['address']) case final address?)
          NftCreator(
            address: address,
            share: _count(creator['share'], NftCreatorShare.new),
            verified: _bool(creator['verified']),
          ),
    ];
  }

  static NftGrouping? _group(Map<String, Object?> group) {
    final key = _string(group['group_key'], NftGroupKey.new);
    if (key == null) return null;
    final address = _address(group['group_value']);
    final metadata = _map(group['collection_metadata']);
    final image = _absoluteUri(metadata['image']);
    return NftGrouping(
      groupKey: key,
      groupValue: address,
      verified: _bool(group['verified']),
      collectionMetadata: key == NftGroupKey.collection && address != null
          ? NftCollection(
              address: address,
              name: _string(metadata['name'], NftCollectionName.new),
              symbol: _string(metadata['symbol'], TokenSymbol.new),
              description: _string(
                metadata['description'],
                TokenDescription.new,
              ),
              image: image == null ? null : TokenImageUri(image),
            )
          : null,
    );
  }

  static NftCompression _compression(Map<String, Object?> fields) {
    return NftCompression(
      eligible: _bool(fields['eligible']),
      compressed: _bool(fields['compressed']),
      dataHash: _string(fields['data_hash'], NftHash.new),
      creatorHash: _string(fields['creator_hash'], NftHash.new),
      collectionHash: _string(fields['collection_hash'], NftHash.new),
      assetDataHash: _string(fields['asset_data_hash'], NftHash.new),
      assetHash: _string(fields['asset_hash'], NftHash.new),
      flags: _count(fields['flags'], NftCompressionFlags.new),
      seq: _count(fields['seq'], NftCompressionSequence.new),
    );
  }

  static NftRoyalty _royalty(Map<String, Object?> fields) {
    return NftRoyalty(
      royaltyModel: _enum(NftRoyaltyModel.values, fields['royalty_model']),
      target: _address(fields['target']),
      percent: _number(fields['percent'], NftRoyaltyPercent.new),
      basisPoints: _count(fields['basis_points'], NftRoyaltyBasisPoints.new),
      basisPointsRaw: _count(
        fields['basis_points_raw'],
        NftRoyaltyBasisPoints.new,
      ),
      inherited: _bool(fields['inherited']),
      primarySaleHappened: _bool(fields['primary_sale_happened']),
      locked: _bool(fields['locked']),
    );
  }

  static NftSupply _supply(Map<String, Object?> fields) {
    final mint = _address(fields['master_edition_mint']);
    return NftSupply(
      printMaxSupply: _count(fields['print_max_supply'], NftPrintSupply.new),
      printCurrentSupply: _count(
        fields['print_current_supply'],
        NftPrintSupply.new,
      ),
      editionNonce: _count(fields['edition_nonce'], NftEditionNonce.new),
      editionNumber: _count(fields['edition_number'], NftEditionNumber.new),
      masterEditionMint: mint == null ? null : MintAccountAddress(mint),
    );
  }

  static NftUses _uses(Map<String, Object?> fields) {
    return NftUses(
      useMethod: _enum(NftUseMethod.values, fields['use_method']),
      remaining: _count(fields['remaining'], NftUseCount.new),
      total: _count(fields['total'], NftUseCount.new),
    );
  }

  static NftTokenInfo _tokenInfo(Map<String, Object?> fields) {
    final address = _address(fields['associated_token_address']);
    return NftTokenInfo(
      symbol: _string(fields['symbol'], TokenSymbol.new),
      balance: _amount(fields['balance']),
      supply: _amount(fields['supply']),
      decimals: _count(fields['decimals'], TokenDecimals.new, max: 255),
      tokenProgram: _address(fields['token_program']),
      associatedTokenAddress: address == null
          ? null
          : TokenAccountAddress(address),
      mintAuthority: _address(fields['mint_authority']),
      freezeAuthority: _address(fields['freeze_authority']),
      priceInfo: _decodeObject(fields['price_info'], (price) {
        return NftPriceInfo(
          currency: _string(price['currency'], NftPriceCurrency.new),
          pricePerToken: _number(price['price_per_token'], NftPrice.new),
          totalPrice: _number(price['total_price'], NftPrice.new),
        );
      }),
    );
  }

  static NftInscription _inscription(Map<String, Object?> fields) {
    return NftInscription(
      order: _count(fields['order'], NftInscriptionOrder.new),
      size: _count(fields['size'], NftInscriptionSize.new),
      contentType: _string(
        fields['contentType'] ?? fields['content_type'],
        TokenFileMimeType.new,
      ),
      encoding: _string(fields['encoding'], NftInscriptionEncoding.new),
      validationHash: _string(
        fields['validationHash'] ?? fields['validation_hash'],
        NftHash.new,
      ),
      inscriptionDataAccount: _address(
        fields['inscriptionDataAccount'] ?? fields['inscription_data_account'],
      ),
    );
  }

  static NftSpl20 _spl20(Map<String, Object?> fields) {
    return NftSpl20(
      p: _string(fields['p'], NftSpl20Protocol.new),
      op: _string(fields['op'], NftSpl20Operation.new),
      tick: _string(fields['tick'], NftSpl20Ticker.new),
      amt: _string(fields['amt'], NftSpl20Amount.new),
    );
  }

  static NftFile _file(Map<String, Object?> file) {
    final uri = _absoluteUri(file['uri']);
    final cdnUri = _absoluteUri(file['cdn_uri']);
    return NftFile(
      uri: uri == null ? null : TokenFileUri(uri),
      mime: _string(file['mime'], TokenFileMimeType.new),
      cdnUri: cdnUri == null ? null : TokenFileUri(cdnUri),
    );
  }

  static Uri? _firstImage(List<NftFile> files) {
    for (final file in files) {
      final uri = file.uri ?? file.cdnUri;
      if (uri != null && file.mime?.value.startsWith('image/') == true) {
        return uri.value;
      }
    }
    return null;
  }

  static TokenMetadataAttribute? _attribute(Map<String, Object?> fields) {
    final trait = _text(fields['trait_type']);
    final value = fields['value'];
    if (trait == null ||
        (value is! String && value is! num && value is! bool)) {
      return null;
    }
    return TokenMetadataAttribute(
      traitType: TokenTraitType(trait),
      value: TokenTraitValue(value.toString()),
    );
  }

  static T? _decodeObject<T>(
    Object? value,
    T Function(Map<String, Object?>) decode,
  ) {
    return value is Map<String, Object?> ? decode(value) : null;
  }

  static Map<String, Object?> _map(Object? value) {
    return value is Map<String, Object?> ? value : const {};
  }

  static Iterable<Map<String, Object?>> _objects(Object? value) {
    return value is List ? value.whereType<Map<String, Object?>>() : const [];
  }

  static T? _enum<T extends Enum>(List<T> values, Object? name) {
    return values.where((value) => value.name == name).firstOrNull;
  }

  static T? _string<T>(Object? value, T? Function(String) create) {
    final text = _text(value);
    return text == null ? null : create(text);
  }

  static bool? _bool(Object? value) => value is bool ? value : null;

  static T? _number<T>(Object? value, T Function(num) create) {
    return value is num && value.isFinite ? create(value) : null;
  }

  static T? _count<T>(Object? value, T Function(int) create, {int? max}) {
    if (value is! int || value < 0 || (max != null && value > max)) return null;
    return create(value);
  }

  static TokenAmount? _amount(Object? value) {
    if (value is! int && value is! String) return null;
    final amount = BigInt.tryParse(value.toString());
    return amount == null || amount.isNegative ? null : TokenAmount(amount);
  }

  static AccountAddress? _address(Object? value) {
    if (value is! String) return null;
    try {
      return _parseAddress(value);
    } on JsonRpcInvalidResponse {
      return null;
    }
  }

  static NftStandard? _decodeStandard(
    NftInterface interface,
    Map<String, Object?> item,
    Object? tokenStandard,
  ) {
    final compression = item['compression'];
    switch (interface) {
      case NftInterface.mplCoreAsset:
        return _core(item);
      case NftInterface.mplBubblegumV2:
        return _decodeBubblegum(item);
      case NftInterface.v1Nft ||
          NftInterface.v2Nft ||
          NftInterface.v1Print ||
          NftInterface.legacyNft ||
          NftInterface.programmableNft:
        return switch (compression) {
          {'compressed': true} => _decodeBubblegum(item),
          {'compressed': false} ||
          null => _decodeTokenMetadata(interface, tokenStandard, item),
          _ => throw const JsonRpcInvalidResponse(),
        };
    }
  }

  static NftStandard? _decodeTokenMetadata(
    NftInterface interface,
    Object? rawTokenStandard,
    Map<String, Object?> item,
  ) {
    if (rawTokenStandard == 'Fungible' || rawTokenStandard == 'FungibleAsset') {
      return null;
    }
    final tokenStandard = switch ((rawTokenStandard, interface)) {
      ('NonFungible', _) => TokenMetadataNftKind.nonFungible,
      ('NonFungibleEdition', _) ||
      (null, NftInterface.v1Print) => TokenMetadataNftKind.nonFungibleEdition,
      ('ProgrammableNonFungible', _) || (null, NftInterface.programmableNft) =>
        TokenMetadataNftKind.programmableNonFungible,
      ('ProgrammableNonFungibleEdition', _) =>
        TokenMetadataNftKind.programmableNonFungibleEdition,
      _ => null,
    };
    return NftStandard.tokenMetadata(
      tokenStandard: tokenStandard,
      supply: _decodeObject(item['supply'], _supply),
      tokenInfo: _decodeObject(item['token_info'], _tokenInfo),
      mintExtensions: _decodeObject(item['mint_extensions'], NftProperties.new),
    );
  }

  static NftStandard _decodeBubblegum(Map<String, Object?> item) {
    final compression = _map(item['compression']);
    if (compression
        case {
          'compressed': true,
          'tree': final String tree,
          'leaf_id': final int leafId,
        }
        when leafId >= 0) {
      return NftStandard.bubblegum(
        tree: _parseAddress(tree),
        leafId: NftLeafId(leafId),
        compression: _compression(compression),
        creatorsRaw: item['creators_raw'] is List
            ? _creators(item['creators_raw'])
            : null,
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
    } on FormatException {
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

  static Uri? _absoluteUri(Object? value) {
    final text = _text(value);
    final uri = text == null ? null : Uri.tryParse(text);
    return uri != null && uri.hasScheme ? uri : null;
  }
}
