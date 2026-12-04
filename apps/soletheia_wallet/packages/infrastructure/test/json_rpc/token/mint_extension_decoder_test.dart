import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:infrastructure/src/json_rpc/token/mint_extension_decoder.dart';
import 'package:test/test.dart';

void main() {
  final address = AccountAddress(Uint8List(32)..last = 42);
  final mint = MintAccountAddress(address);

  List<int> tlv(int id, List<int> payload) {
    return [
      id & 255,
      id >> 8,
      payload.length & 255,
      payload.length >> 8,
      ...payload,
    ];
  }

  List<MintExtension> decode(List<int> entries) {
    return MintExtensionDecoder.read(
      Uint8List.fromList([...(Uint8List(166)..[165] = 1), ...entries]),
      mint,
    );
  }

  test(
    'retains base metadata when the additional field vector is truncated',
    () {
      final payload = [
        ...Uint8List(32), ...address.bytes,
        1, 0, 0, 0, 65, // Name.
        1, 0, 0, 0, 66, // Symbol.
        0, 0, 0, 0, // URI.
        1, 0, 0, 0, // One key-value pair.
        1, 0, 0, 0, 67, 20, 0, 0, 0, 68, // Incomplete value.
      ];
      expect(decode(tlv(19, payload)), const [
        MintExtension.known(
          MintExtensionType.tokenMetadata,
          value: MintExtensionValue.metadata(
            TokenName('A'),
            TokenSymbol('B'),
            null,
          ),
        ),
      ]);
    },
  );

  test('recognizes the official mint extension discriminants', () {
    const ids = [
      1,
      3,
      4,
      6,
      9,
      10,
      12,
      14,
      16,
      18,
      19,
      20,
      21,
      22,
      23,
      24,
      25,
      26,
      28,
    ];
    final entries = decode([for (final id in ids) ...tlv(id, [])]);
    expect(
      entries.whereType<KnownMintExtension>().map((entry) => entry.type),
      MintExtensionType.values,
    );
  });

  test(
    'distinguishes extension authorities from their referenced accounts',
    () {
      final authority = AccountAddress(Uint8List(32)..last = 17);
      final reference = [...authority.bytes, ...address.bytes];
      final entries = decode([
        ...tlv(18, reference),
        ...tlv(20, reference),
        ...tlv(22, reference),
        ...tlv(14, reference),
        ...tlv(12, address.bytes),
        ...tlv(3, address.bytes),
        ...tlv(28, address.bytes),
        ...tlv(18, [...authority.bytes, ...Uint8List(32)]),
      ]);
      expect(
        entries.whereType<KnownMintExtension>().map((entry) => entry.value),
        [
          MintExtensionValue.metadataPointer(
            authority: authority,
            metadataAddress: address,
          ),
          MintExtensionValue.groupPointer(
            authority: authority,
            groupAddress: address,
          ),
          MintExtensionValue.groupMemberPointer(
            authority: authority,
            memberAddress: address,
          ),
          MintExtensionValue.transferHook(
            authority: authority,
            programId: address,
          ),
          MintExtensionValue.permanentDelegate(address),
          MintExtensionValue.mintCloseAuthority(address),
          MintExtensionValue.permissionedBurn(address),
          MintExtensionValue.metadataPointer(
            authority: authority,
            metadataAddress: null,
          ),
        ],
      );
    },
  );

  test(
    'decodes little-endian schedules, signed rates, switches, and group data',
    () {
      final fee = ByteData(108)
        ..setUint64(64, 417, Endian.little)
        ..setUint64(72, 52, Endian.little) // Older schedule.
        ..setUint64(80, 1500, Endian.little)
        ..setUint16(88, 10, Endian.little)
        ..setUint64(90, 560, Endian.little)
        ..setUint64(98, 4800, Endian.little)
        ..setUint16(106, 275, Endian.little);
      final withdrawAuthority = AccountAddress(Uint8List(32)..last = 57);
      final feeBytes = fee.buffer.asUint8List()
        ..setRange(0, 32, address.bytes)
        ..setRange(32, 64, withdrawAuthority.bytes);
      final rate = ByteData(52)..setInt16(50, -25, Endian.little);
      final group = ByteData(80)..setUint64(64, 9, Endian.little);
      final groupBytes = group.buffer.asUint8List()..fillRange(72, 80, 255);
      final member = ByteData(72)..setUint64(64, 123, Endian.little);
      final memberBytes = member.buffer.asUint8List()
        ..setRange(32, 64, address.bytes);
      final scale = ByteData(56)
        ..setFloat64(32, 1.25, Endian.little)
        ..setInt64(40, 100, Endian.little)
        ..setFloat64(48, 2.50, Endian.little);
      final entries = decode([
        ...tlv(1, feeBytes),
        ...tlv(3, address.bytes),
        ...tlv(4, Uint8List(65)..[32] = 1),
        ...tlv(6, [2]),
        ...tlv(10, rate.buffer.asUint8List()),
        ...tlv(14, Uint8List(64)..setRange(32, 64, address.bytes)),
        ...tlv(16, Uint8List(129)..[64] = 1),
        ...tlv(20, Uint8List(64)),
        ...tlv(21, groupBytes),
        ...tlv(23, memberBytes),
        ...tlv(25, scale.buffer.asUint8List()),
        ...tlv(26, Uint8List(33)),
      ]);
      expect(
        entries.whereType<KnownMintExtension>().map((entry) => entry.value),
        [
          MintExtensionValue.transferFeeConfig(
            transferFeeConfigAuthority: address,
            withdrawWithheldAuthority: withdrawAuthority,
            withheldAmount: TokenAmount(BigInt.from(417)),
            olderTransferFee: TransferFee(
              epoch: Epoch(BigInt.from(52)),
              maximumFee: TokenAmount(BigInt.from(1500)),
              transferFeeBasisPoints: TransferFeeBasisPoints(10),
            ),
            newerTransferFee: TransferFee(
              epoch: Epoch(BigInt.from(560)),
              maximumFee: TokenAmount(BigInt.from(4800)),
              transferFeeBasisPoints: TransferFeeBasisPoints(275),
            ),
          ),
          MintExtensionValue.mintCloseAuthority(address),
          const MintExtensionValue.autoApproval(autoApproveNewAccounts: true),
          const MintExtensionValue.defaultState(
            DefaultTokenAccountState.frozen,
          ),
          MintExtensionValue.interestRate(InterestRateBasisPoints(-25)),
          MintExtensionValue.transferHook(programId: address),
          const MintExtensionValue.harvestToMint(harvestToMintEnabled: true),
          const MintExtensionValue.groupPointer(groupAddress: null),
          MintExtensionValue.group(
            TokenGroup(
              size: TokenGroupSize(BigInt.from(9)),
              maxSize: TokenGroupSize((BigInt.one << 64) - BigInt.one),
            ),
          ),
          MintExtensionValue.groupMember(
            address,
            TokenGroupMemberNumber(BigInt.from(123)),
          ),
          MintExtensionValue.scale(
            ScaledUiAmountMultiplier(1.25),
            ScaledUiAmountMultiplier(2.5),
            const UnixTimestamp(100),
          ),
          const MintExtensionValue.pausable(paused: false),
        ],
      );
    },
  );

  test('keeps other extensions when a transfer fee rate exceeds 100%', () {
    for (final offset in [88, 106]) {
      final fee = ByteData(108)..setUint16(offset, 10001, Endian.little);
      expect(
        decode([...tlv(1, fee.buffer.asUint8List()), ...tlv(9, [])]),
        const [
          MintExtension.known(MintExtensionType.transferFeeConfig),
          MintExtension.known(MintExtensionType.nonTransferable),
        ],
      );
    }
  });

  test('decodes absent fee authorities and zero fees', () {
    final fee = TransferFee(
      epoch: Epoch(BigInt.zero),
      maximumFee: TokenAmount(BigInt.zero),
      transferFeeBasisPoints: TransferFeeBasisPoints(0),
    );
    expect(decode(tlv(1, Uint8List(108))), [
      MintExtension.known(
        MintExtensionType.transferFeeConfig,
        value: MintExtensionValue.transferFeeConfig(
          transferFeeConfigAuthority: null,
          withdrawWithheldAuthority: null,
          withheldAmount: TokenAmount(BigInt.zero),
          olderTransferFee: fee,
          newerTransferFee: fee,
        ),
      ),
    ]);
  });

  test('retains extension types when their state or values are invalid', () {
    final group = ByteData(80)..setUint64(64, 1, Endian.little);
    for (final offset in [32, 48]) {
      final scale = ByteData(56)
        ..setFloat64(32, 1, Endian.little)
        ..setFloat64(48, 1, Endian.little)
        ..setFloat64(offset, double.nan, Endian.little);
      expect(
        decode([
          ...tlv(21, group.buffer.asUint8List()),
          ...tlv(25, scale.buffer.asUint8List()),
          ...tlv(6, [0]),
          ...tlv(6, [3]),
          ...tlv(6, [1]),
        ]),
        const [
          MintExtension.known(MintExtensionType.tokenGroup),
          MintExtension.known(MintExtensionType.scaledUiAmount),
          MintExtension.known(MintExtensionType.defaultAccountState),
          MintExtension.known(MintExtensionType.defaultAccountState),
          MintExtension.known(
            MintExtensionType.defaultAccountState,
            value: MintExtensionValue.defaultState(
              DefaultTokenAccountState.initialized,
            ),
          ),
        ],
      );
    }
  });

  test(
    'skips unavailable values and stops at a truncated record or padding',
    () {
      for (final tail in [
        [12, 0, 32, 0, 1],
        [0, 0, 0, 0, ...tlv(9, [])],
        [26],
      ]) {
        expect(
          decode([
            ...tlv(18, [1]),
            ...tlv(300, [1, 2]),
            ...tail,
          ]),
          [
            const MintExtension.known(MintExtensionType.metadataPointer),
            MintExtension.unknown(MintExtensionTypeId(300)),
          ],
        );
      }
    },
  );
}
