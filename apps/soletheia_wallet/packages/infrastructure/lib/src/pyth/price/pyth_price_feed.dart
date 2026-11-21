import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/price.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';

import '../../json_rpc/json_rpc_account_data.dart';

class PythPriceFeed {
  PythPriceFeed._(this.address, String hexId)
    : _id = [
        for (var i = 0; i < hexId.length; i += 2)
          int.parse(hexId.substring(i, i + 2), radix: 16),
      ];

  final String address;
  final List<int> _id;

  // Pyth Core sponsored shard 0: https://docs.pyth.network/pro/sponsored-feeds
  static final mainnet = Map<Asset, PythPriceFeed>.unmodifiable({
    const Asset.sol(): PythPriceFeed._(
      '7UVimffxr9ow1uXYxsr4LHAcV58mLzhmwaeKvJ1pjLiE',
      'ef0d8b6fda2ceba41da15d4095d1da392a0d2f8ed0c6c7bc0f4cfac8c280b56d',
    ),
    Asset.token(
      MintAccountAddress(
        AccountAddress(
          base58.decode('EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v'),
        ),
      ),
    ): PythPriceFeed._(
      'Dpw1EAVrSB1ibxiDQyTAW6Zip3J4Btk2x4SgApQCeFbX',
      'eaa020c61cc479712813461ce153894a96a6c00b21ed0cfc2798d1f9a9e9c94a',
    ),
  });

  static const _receiver = 'rec5EKMGg6MxZYaMdyBfgwp4d5rB9T1VQH5pJv5LtFJ';
  static const _discriminator = [34, 241, 35, 99, 157, 126, 244, 205];
  // Anchor PriceUpdateV2: discriminator, authority, Full tag, message, posted slot.
  // Partial verification has a different message offset and is never accepted.
  static const _verificationOffset = 8 + 32;
  static const _feedIdOffset = _verificationOffset + 1;
  static const _priceOffset = _feedIdOffset + 32;
  static const _confidenceOffset = _priceOffset + 8;
  static const _exponentOffset = _confidenceOffset + 8;
  static const _publishTimeOffset = _exponentOffset + 4;
  static const _fullUpdateLength = _publishTimeOffset + 8 * 5;

  PriceObservation? decode(JsonRpcAccountData account) {
    final bytes = account.bytes;
    if (account.owner != _receiver ||
        bytes.length < _fullUpdateLength ||
        bytes[_verificationOffset] != 1 ||
        !const ListEquality<int>().equals(
          Uint8List.sublistView(bytes, 0, 8),
          _discriminator,
        ) ||
        !const ListEquality<int>().equals(
          Uint8List.sublistView(bytes, _feedIdOffset, _priceOffset),
          _id,
        )) {
      return null;
    }

    final data = ByteData.sublistView(bytes);
    final publishedAt = PricePublishTime.tryFromUnixSeconds(
      data.getInt64(_publishTimeOffset, Endian.little),
    );
    if (publishedAt == null) return null;
    final exponent = data.getInt32(_exponentOffset, Endian.little);
    final confidence = BigInt.from(
      data.getUint64(_confidenceOffset, Endian.little),
    ).toUnsigned(64);
    return PriceObservation(
      price: FiatPrice.usd(
        mantissa: BigInt.from(data.getInt64(_priceOffset, Endian.little)),
        exponent: exponent,
      ),
      confidence: FiatPrice.usd(mantissa: confidence, exponent: exponent),
      publishedAt: publishedAt,
    );
  }
}
