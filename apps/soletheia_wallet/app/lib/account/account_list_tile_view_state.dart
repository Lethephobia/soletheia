import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'account_list_tile_view_state.freezed.dart';

@freezed
abstract class AccountListTileViewState with _$AccountListTileViewState {
  const factory AccountListTileViewState({
    required Account? account,
    required ProgramDisplayInfo? program,
    required bool isNotFound,
    required bool isRetrying,
  }) = _AccountListTileViewState;
}
