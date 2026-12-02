import 'package:application/wallet_account.dart';
import 'package:infrastructure/keypair.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'keypair_file_saver.g.dart';

@riverpod
KeypairFileSaver keypairFileSaver(Ref ref) => PigeonKeypairFileSaver();
