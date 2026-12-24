import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const NftTransferResolver resolver = DefaultNftTransferResolver();
  final owner = AccountAddress(Uint8List(32)..last = 1);
  final other = AccountAddress(Uint8List(32)..last = 2);
  final mint = MintAccount(
    address: MintAccountAddress(AccountAddress(Uint8List(32)..last = 3)),
    data: AccountData(Uint8List(0)),
    lamports: Lamports(BigInt.zero),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
    extensions: const [MintExtension.known(MintExtensionType.tokenMetadata)],
  );
  final source = TokenAccount(
    address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = 4)),
    owner: owner,
    data: mint.data,
    lamports: mint.lamports,
    mint: mint.address,
    amount: mint.supply,
    delegatedAmount: TokenAmount(BigInt.zero),
    program: mint.program,
    isAssociated: true,
  );
  final nft = Nft(
    id: NftAssetId(mint.address.value),
    ownership: NftOwnership(owner: owner),
    standard: NftStandard.token2022(mintAccount: mint, tokenAccount: source),
  );
  final original = source.copyWith(
    program: TokenProgram.original,
    isAssociated: false,
  );

  Nft metaplex({
    TokenAccount? account,
    MintAccount? mintAccount,
    NftTokenInfo? info,
    TokenMetadataNftKind? kind = TokenMetadataNftKind.nonFungible,
  }) {
    return nft.copyWith(
      standard: NftStandard.tokenMetadata(
        tokenStandard: kind,
        tokenInfo: info,
        tokenAccount: account,
        mintAccount: mintAccount,
      ),
    );
  }

  Nft withExtension(MintExtension extension) {
    return nft.copyWith(
      standard: NftStandard.token2022(
        mintAccount: mint.copyWith(extensions: [...mint.extensions, extension]),
        tokenAccount: source,
      ),
    );
  }

  void expectUnavailable(Nft asset, NftTransferUnavailableReason reason) {
    final result = resolver.resolve(asset, owner: owner);
    expect(result, NftTransferResolution.unavailable(reason));
    expect(result.canSend, isFalse);
  }

  test('resolves the one unit held by a Token-2022 account', () {
    final result = resolver.resolve(nft, owner: owner);
    expect(result.canSend, isTrue);
    expect(
      result,
      NftTransferResolution.resolved(
        source: source,
        decimals: TokenDecimals(0),
      ),
    );
  });

  for (final kind in [
    TokenMetadataNftKind.nonFungible,
    TokenMetadataNftKind.nonFungibleEdition,
  ]) {
    test('uses the actual non-ATA for $kind even without mint data', () {
      final asset = metaplex(
        account: original,
        kind: kind,
        info: NftTokenInfo(
          associatedTokenAddress: TokenAccountAddress(other),
          tokenProgram: original.ownerProgram,
        ),
      );
      expect(
        resolver.resolve(asset, owner: owner),
        NftTransferResolution.resolved(
          source: original,
          decimals: TokenDecimals(0),
        ),
      );
    });
  }

  test(
    'accepts Metaplex on Token-2022 independently of native NFT detection',
    () {
      final asset = metaplex(
        account: source,
        mintAccount: mint.copyWith(isMetaplexNft: true, extensions: const []),
      );
      expect(resolver.resolve(asset, owner: owner).canSend, isTrue);
    },
  );

  test('does not substitute a delegate or close authority for the owner', () {
    final delegated = metaplex(
      account: original.copyWith(delegate: other, closeAuthority: other),
    );
    expect(resolver.resolve(delegated, owner: owner).canSend, isTrue);
    expect(resolver.resolve(delegated, owner: other).canSend, isFalse);
    expectUnavailable(
      metaplex(account: original.copyWith(owner: other)),
      NftTransferUnavailableReason.notOwned,
    );
    expectUnavailable(
      nft.copyWith(ownership: NftOwnership(owner: other)),
      NftTransferUnavailableReason.notOwned,
    );
  });

  test('rejects burnt, frozen and non-transferable assets', () {
    expectUnavailable(
      nft.copyWith(burnt: true),
      NftTransferUnavailableReason.burnt,
    );
    expectUnavailable(
      nft.copyWith(ownership: NftOwnership(owner: owner, frozen: true)),
      NftTransferUnavailableReason.frozen,
    );
    expectUnavailable(
      metaplex(account: original.copyWith(frozen: true)).copyWith(
        ownership: NftOwnership(owner: owner, frozen: false),
      ),
      NftTransferUnavailableReason.frozen,
    );
    expectUnavailable(
      nft.copyWith(
        ownership: NftOwnership(owner: owner, nonTransferable: true),
      ),
      NftTransferUnavailableReason.nonTransferable,
    );
    expectUnavailable(
      withExtension(
        const MintExtension.known(MintExtensionType.nonTransferable),
      ),
      NftTransferUnavailableReason.nonTransferable,
    );
  });

  test('never falls back to TransferChecked for other standards', () {
    for (final asset in [
      nft.copyWith(standard: const NftStandard.core()),
      nft.copyWith(
        standard: NftStandard.bubblegum(
          tree: other,
          leafId: const NftLeafId(1),
          compression: const NftCompression(compressed: true),
        ),
      ),
      metaplex(account: original, kind: null),
      metaplex(
        account: original,
        kind: TokenMetadataNftKind.programmableNonFungible,
      ),
      metaplex(
        account: original,
        kind: TokenMetadataNftKind.programmableNonFungibleEdition,
      ),
      metaplex(account: original)
          .copyWith(interface: NftInterface.programmableNft),
    ]) {
      expectUnavailable(
        asset,
        NftTransferUnavailableReason.unsupportedStandard,
      );
    }
  });

  test('requires a held account and Token-2022 mint extensions', () {
    expectUnavailable(
      metaplex(info: NftTokenInfo(associatedTokenAddress: source.address)),
      NftTransferUnavailableReason.sourceUnavailable,
    );
    expectUnavailable(
      metaplex(account: source),
      NftTransferUnavailableReason.sourceUnavailable,
    );
  });

  test('rejects inconsistent IDs, programs, amounts and decimals', () {
    for (final asset in [
      nft.copyWith(id: NftAssetId(other)),
      nft.copyWith(
        standard: NftStandard.token2022(
          mintAccount: mint.copyWith(extensions: const []),
          tokenAccount: source,
        ),
      ),
      metaplex(account: original.copyWith(mint: MintAccountAddress(other))),
      metaplex(account: original.copyWith(amount: TokenAmount(BigInt.zero))),
      metaplex(account: original.copyWith(amount: TokenAmount(BigInt.two))),
      metaplex(account: original.copyWith(isNative: Lamports(BigInt.one))),
      metaplex(account: original, mintAccount: mint),
      metaplex(
        account: original,
        info: NftTokenInfo(supply: TokenAmount(BigInt.two)),
      ),
      metaplex(
        account: original,
        info: NftTokenInfo(tokenProgram: mint.ownerProgram),
      ),
      metaplex(
        account: original,
        info: NftTokenInfo(decimals: TokenDecimals(1)),
      ),
      metaplex(
        account: source,
        mintAccount: mint.copyWith(address: MintAccountAddress(other)),
      ),
      metaplex(
        account: source,
        mintAccount: mint.copyWith(supply: TokenAmount(BigInt.two)),
      ),
      metaplex(
        account: source,
        mintAccount: mint.copyWith(decimals: TokenDecimals(1)),
      ),
    ]) {
      expectUnavailable(asset, NftTransferUnavailableReason.invalidSource);
    }
  });

  test('checks pause and transfer hook state before offering a transfer', () {
    final paused = withExtension(
      const MintExtension.known(
        MintExtensionType.pausable,
        value: MintExtensionValue.pausable(paused: true),
      ),
    );
    expectUnavailable(paused, NftTransferUnavailableReason.paused);
    for (final extension in [
      const MintExtension.known(MintExtensionType.pausable),
      const MintExtension.known(MintExtensionType.transferHook),
      MintExtension.known(
        MintExtensionType.transferHook,
        value: MintExtensionValue.transferHook(programId: other),
      ),
      const MintExtension.known(MintExtensionType.transferFeeConfig),
    ]) {
      expectUnavailable(
        withExtension(extension),
        NftTransferUnavailableReason.unsupportedExtension,
      );
    }
    for (final extension in const [
      MintExtension.known(
        MintExtensionType.pausable,
        value: MintExtensionValue.pausable(paused: false),
      ),
      MintExtension.known(
        MintExtensionType.transferHook,
        value: MintExtensionValue.transferHook(programId: null),
      ),
    ]) {
      expect(
        resolver.resolve(withExtension(extension), owner: owner).canSend,
        isTrue,
      );
    }
  });

  test('requires both fee schedules to leave the recipient one unit', () {
    final fee = TransferFee(
      epoch: Epoch(BigInt.zero),
      maximumFee: TokenAmount(BigInt.one),
      transferFeeBasisPoints: TransferFeeBasisPoints(1),
    );
    final noFee = fee.copyWith(
      transferFeeBasisPoints: TransferFeeBasisPoints(0),
    );
    final capped = fee.copyWith(maximumFee: TokenAmount(BigInt.zero));
    for (final (older, newer, canSend) in [
      (fee, capped, false),
      (noFee, fee, false),
      (noFee, capped, true),
    ]) {
      final asset = withExtension(
        MintExtension.known(
          MintExtensionType.transferFeeConfig,
          value: MintExtensionValue.transferFeeConfig(
            transferFeeConfigAuthority: null,
            withdrawWithheldAuthority: null,
            withheldAmount: TokenAmount(BigInt.zero),
            olderTransferFee: older,
            newerTransferFee: newer,
          ),
        ),
      );
      expect(resolver.resolve(asset, owner: owner).canSend, canSend);
    }
  });
}
