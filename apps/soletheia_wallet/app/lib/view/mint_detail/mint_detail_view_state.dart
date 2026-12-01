import 'package:application/token.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'mint_detail_view_state.freezed.dart';

@freezed
abstract class MintDetailViewState with _$MintDetailViewState {
  const factory MintDetailViewState({
    TokenOffchainMetadata? offchain,
    @Default(TokenAdditionalMetadata.empty())
    TokenAdditionalMetadata additionalMetadata,
  }) = _MintDetailViewState;
}
