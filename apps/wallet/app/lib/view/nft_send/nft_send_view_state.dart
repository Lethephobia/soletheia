import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_send_view_state.freezed.dart';

@freezed
abstract class NftSendViewState with _$NftSendViewState {
  const NftSendViewState._();

  const factory NftSendViewState({
    required Nft nft,
    required NftTransferCheckedResolution transfer,
    required String destination,
    TransferCheckedInstructionDraft? original,
    AsyncValue<TransferCheckedDestination?>? resolution,
    @Default({})
    Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned,
    @Default(false) bool submitted,
  }) = _NftSendViewState;

  TokenDisplayInfo get info => TokenDisplayInfo(
    name: nft.name,
    symbol: nft.symbol,
    image: nft.image,
  );

  bool get hasChanges =>
      destination != (original?.destination.value.toBase58() ?? '');

  bool get checkingDestination =>
      resolution is AsyncLoading ||
      resolution?.error is TransferCheckedDestinationReadFailed;
}
