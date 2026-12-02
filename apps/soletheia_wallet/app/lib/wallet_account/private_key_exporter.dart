import 'package:application/wallet_account.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'private_key_exporter.g.dart';

@riverpod
PrivateKeyExporter privateKeyExporter(Ref ref) =>
    const RustPrivateKeyExporter();
