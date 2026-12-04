import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';

import 'token_metadata_fields.dart';

class MintExtensionDecoder {
  /// Extended mints have a 165-byte padded base and a one-byte account type.
  static const _tlvOffset = 166;

  static List<MintExtension> read(Uint8List bytes, MintAccountAddress mint) {
    final data = ByteData.sublistView(bytes);
    final extensions = <MintExtension>[];
    var offset = _tlvOffset;
    while (offset + 4 <= bytes.length) {
      final id = MintExtensionTypeId(data.getUint16(offset, Endian.little));
      final length = data.getUint16(offset + 2, Endian.little);
      offset += 4;
      if (id.value == 0 || offset + length > bytes.length) break;
      final type = MintExtensionType.fromId(id);
      if (type == null) {
        extensions.add(MintExtension.unknown(id));
      } else {
        final payload = Uint8List.sublistView(bytes, offset, offset + length);
        extensions.add(
          MintExtension.known(type, value: _value(type, payload, mint)),
        );
      }
      offset += length;
    }
    return extensions;
  }

  static MintExtensionValue? _value(
    MintExtensionType type,
    Uint8List bytes,
    MintAccountAddress mint,
  ) {
    final data = ByteData.sublistView(bytes);
    switch (type) {
      case MintExtensionType.metadataPointer:
        return bytes.length == 64
            ? MintExtensionValue.metadataPointer(
                authority: _optionalAddress(bytes, 0),
                metadataAddress: _optionalAddress(bytes, 32),
              )
            : null;
      case MintExtensionType.groupPointer:
        return bytes.length == 64
            ? MintExtensionValue.groupPointer(
                authority: _optionalAddress(bytes, 0),
                groupAddress: _optionalAddress(bytes, 32),
              )
            : null;
      case MintExtensionType.groupMemberPointer:
        return bytes.length == 64
            ? MintExtensionValue.groupMemberPointer(
                authority: _optionalAddress(bytes, 0),
                memberAddress: _optionalAddress(bytes, 32),
              )
            : null;
      case MintExtensionType.transferHook:
        return bytes.length == 64
            ? MintExtensionValue.transferHook(
                authority: _optionalAddress(bytes, 0),
                programId: _optionalAddress(bytes, 32),
              )
            : null;
      case MintExtensionType.permanentDelegate:
        return bytes.length == 32
            ? MintExtensionValue.permanentDelegate(_optionalAddress(bytes, 0))
            : null;
      case MintExtensionType.mintCloseAuthority:
        return bytes.length == 32
            ? MintExtensionValue.mintCloseAuthority(_optionalAddress(bytes, 0))
            : null;
      case MintExtensionType.permissionedBurn:
        return bytes.length == 32
            ? MintExtensionValue.permissionedBurn(_optionalAddress(bytes, 0))
            : null;
      case MintExtensionType.tokenMetadata:
        final fields = TokenMetadataFields.readTokenMetadata(bytes, mint);
        return fields == null
            ? null
            : MintExtensionValue.metadata(
                fields.name,
                fields.symbol,
                fields.uri,
                updateAuthority: fields.updateAuthority,
                additionalMetadata: fields.additionalMetadata,
              );
      case MintExtensionType.transferFeeConfig:
        if (bytes.length != 108) return null;
        try {
          return MintExtensionValue.transferFeeConfig(
            transferFeeConfigAuthority: _optionalAddress(bytes, 0),
            withdrawWithheldAuthority: _optionalAddress(bytes, 32),
            withheldAmount: TokenAmount(_u64(data, 64)),
            olderTransferFee: _transferFee(data, 72),
            newerTransferFee: _transferFee(data, 90),
          );
        } on TransferFeeBasisPointsOutOfRange {
          return null;
        }
      case MintExtensionType.interestBearingConfig:
        return bytes.length == 52
            ? MintExtensionValue.interestRate(
                InterestRateBasisPoints(data.getInt16(50, Endian.little)),
              )
            : null;
      case MintExtensionType.defaultAccountState:
        if (bytes.length != 1) return null;
        return switch (bytes.first) {
          1 => const MintExtensionValue.defaultState(
            DefaultTokenAccountState.initialized,
          ),
          2 => const MintExtensionValue.defaultState(
            DefaultTokenAccountState.frozen,
          ),
          _ => null,
        };
      case MintExtensionType.confidentialTransferMint:
        return bytes.length == 65
            ? MintExtensionValue.autoApproval(
                autoApproveNewAccounts: bytes[32] != 0,
              )
            : null;
      case MintExtensionType.confidentialTransferFeeConfig:
        return bytes.length == 129
            ? MintExtensionValue.harvestToMint(
                harvestToMintEnabled: bytes[64] != 0,
              )
            : null;
      case MintExtensionType.pausable:
        return bytes.length == 33
            ? MintExtensionValue.pausable(paused: bytes[32] != 0)
            : null;
      case MintExtensionType.tokenGroup:
        if (bytes.length != 80) return null;
        try {
          return MintExtensionValue.group(
            TokenGroup(
              size: TokenGroupSize(_u64(data, 64)),
              maxSize: TokenGroupSize(_u64(data, 72)),
            ),
          );
        } on TokenGroupSizeExceedsMaximum {
          return null;
        }
      case MintExtensionType.tokenGroupMember:
        return bytes.length == 72
            ? MintExtensionValue.groupMember(
                AccountAddress(Uint8List.sublistView(bytes, 32, 64)),
                TokenGroupMemberNumber(_u64(data, 64)),
              )
            : null;
      case MintExtensionType.scaledUiAmount:
        if (bytes.length != 56) return null;
        try {
          return MintExtensionValue.scale(
            ScaledUiAmountMultiplier(data.getFloat64(32, Endian.little)),
            ScaledUiAmountMultiplier(data.getFloat64(48, Endian.little)),
            UnixTimestamp(data.getInt64(40, Endian.little)),
          );
        } on ScaledUiAmountMultiplierOutOfRange {
          return null;
        }
      case MintExtensionType.nonTransferable:
      case MintExtensionType.confidentialMintBurn:
        return null;
    }
  }

  static TransferFee _transferFee(ByteData data, int offset) {
    return TransferFee(
      epoch: Epoch(_u64(data, offset)),
      maximumFee: TokenAmount(_u64(data, offset + 8)),
      transferFeeBasisPoints: TransferFeeBasisPoints(
        data.getUint16(offset + 16, Endian.little),
      ),
    );
  }

  static AccountAddress? _optionalAddress(Uint8List bytes, int offset) {
    final key = Uint8List.sublistView(
      bytes,
      offset,
      offset + AccountAddress.byteLength,
    );
    return key.every((byte) => byte == 0) ? null : AccountAddress(key);
  }

  static BigInt _u64(ByteData data, int offset) {
    return BigInt.from(data.getUint64(offset, Endian.little)).toUnsigned(64);
  }
}
