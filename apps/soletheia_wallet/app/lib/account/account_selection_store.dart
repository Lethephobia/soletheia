import 'package:application/account.dart';
import 'package:infrastructure/preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../preferences.dart';

part 'account_selection_store.g.dart';

@Riverpod(keepAlive: true)
AccountSelectionStore accountSelectionStore(Ref ref) {
  return PreferencesAccountSelectionStore(
    ref.watch(sharedPreferencesAsyncProvider),
  );
}
