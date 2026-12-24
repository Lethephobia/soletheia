import '../account/account_address.dart';
import '../token/mint_account.dart';
import '../token/mint_extension.dart';
import '../token/mint_extension_type.dart';
import '../token/mint_extension_value.dart';
import '../token/token_account.dart';
import '../token/token_decimals.dart';
import '../token/token_program.dart';
import 'nft.dart';
import 'nft_interface.dart';
import 'nft_standard.dart';
import 'nft_transfer_resolution.dart';
import 'nft_transfer_resolver.dart';
import 'nft_transfer_unavailable_reason.dart';
import 'token_metadata_nft_kind.dart';

final class DefaultNftTransferResolver implements NftTransferResolver {
  const DefaultNftTransferResolver();

  @override
  NftTransferResolution resolve(Nft nft, {required AccountAddress owner}) {
    const unsupported = NftTransferResolution.unavailable(
      NftTransferUnavailableReason.unsupportedStandard,
    );
    const missing = NftTransferResolution.unavailable(
      NftTransferUnavailableReason.sourceUnavailable,
    );
    const invalid = NftTransferResolution.unavailable(
      NftTransferUnavailableReason.invalidSource,
    );
    const notOwned = NftTransferResolution.unavailable(
      NftTransferUnavailableReason.notOwned,
    );
    if (nft.owner != owner) return notOwned;
    if (nft.burnt == true) {
      return const NftTransferResolution.unavailable(
        NftTransferUnavailableReason.burnt,
      );
    }

    final TokenAccount source;
    final MintAccount? mint;
    switch (nft.standard) {
      case CoreNftStandard() || BubblegumNftStandard():
        return unsupported;
      case TokenMetadataNftStandard(
        :final tokenStandard,
        :final tokenAccount,
        :final mintAccount,
        :final tokenInfo,
      ):
        if (nft.interface == NftInterface.programmableNft ||
            (tokenStandard != TokenMetadataNftKind.nonFungible &&
                tokenStandard != TokenMetadataNftKind.nonFungibleEdition)) {
          return unsupported;
        }
        if (tokenAccount == null) return missing;
        source = tokenAccount;
        mint = mintAccount;
        if (tokenInfo != null &&
            ((tokenInfo.tokenProgram ?? source.ownerProgram) !=
                    source.ownerProgram ||
                (tokenInfo.decimals?.value ?? 0) != 0 ||
                (tokenInfo.supply?.value ?? BigInt.one) != BigInt.one)) {
          return invalid;
        }
      case Token2022NftStandard(:final tokenAccount, :final mintAccount):
        if (!mintAccount.isToken2022Nft) return invalid;
        source = tokenAccount;
        mint = mintAccount;
    }

    if (source.owner != owner) return notOwned;
    if (source.mint.value != nft.id.value ||
        source.amount.value != BigInt.one ||
        source.isNative != null ||
        source.mint.isNative) {
      return invalid;
    }
    if (nft.ownership.frozen == true || source.frozen) {
      return const NftTransferResolution.unavailable(
        NftTransferUnavailableReason.frozen,
      );
    }
    if (nft.ownership.nonTransferable == true ||
        mint?.extensionOf(MintExtensionType.nonTransferable) != null) {
      return const NftTransferResolution.unavailable(
        NftTransferUnavailableReason.nonTransferable,
      );
    }

    // DAS may omit the original SPL mint. Token-2022 needs its extensions.
    if (mint == null && source.program == TokenProgram.token2022) {
      return missing;
    }
    if (mint != null) {
      if (mint.address != source.mint ||
          mint.program != source.program ||
          mint.decimals.value != 0 ||
          mint.supply.value != BigInt.one) {
        return invalid;
      }
      final reason = _restriction(mint);
      if (reason != null) return NftTransferResolution.unavailable(reason);
    }
    return NftTransferResolution.resolved(
      source: source,
      decimals: mint?.decimals ?? TokenDecimals(0),
    );
  }

  NftTransferUnavailableReason? _restriction(MintAccount mint) {
    switch (mint.extensionOf(MintExtensionType.pausable)) {
      case null ||
          KnownMintExtension(value: MintExtensionPausable(paused: false)):
        break;
      case KnownMintExtension(value: MintExtensionPausable(paused: true)):
        return NftTransferUnavailableReason.paused;
      default:
        return NftTransferUnavailableReason.unsupportedExtension;
    }
    // The wallet's TransferChecked builder does not attach hook accounts.
    switch (mint.extensionOf(MintExtensionType.transferHook)) {
      case null ||
          KnownMintExtension(value: MintExtensionTransferHook(programId: null)):
        break;
      default:
        return NftTransferUnavailableReason.unsupportedExtension;
    }

    // A positive fee rounds up to the only unit. The epoch can change
    // between preparing the draft and executing it.
    final fees = mint.extensionOf(MintExtensionType.transferFeeConfig);
    if (fees == null) return null;
    if (fees.value case MintExtensionTransferFeeConfig(
      :final olderTransferFee,
      :final newerTransferFee,
    )) {
      for (final fee in [olderTransferFee, newerTransferFee]) {
        if (fee.transferFeeBasisPoints.value > 0 &&
            fee.maximumFee.value > BigInt.zero) {
          return NftTransferUnavailableReason.unsupportedExtension;
        }
      }
      return null;
    }
    return NftTransferUnavailableReason.unsupportedExtension;
  }
}
