import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';

part 'private_key_export_view_model.g.dart';

@riverpod
class PrivateKeyExportViewModel extends _$PrivateKeyExportViewModel {
  @override
  bool build() => false;

  Future<bool> save(AccountAddress address, PrivateKey privateKey) async {
    if (state) return false;
    state = true;
    try {
      return await ref.read(keypairFileSaverProvider).save(address, privateKey);
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
