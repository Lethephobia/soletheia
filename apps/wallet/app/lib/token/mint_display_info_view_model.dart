import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'mint_display_info.dart';

part 'mint_display_info_view_model.g.dart';

@riverpod
TokenDisplayInfo mintDisplayInfoViewModel(
  Ref ref,
  MintAccountAddress mint,
) {
  return ref.watch(mintDisplayInfoProvider(mint));
}
