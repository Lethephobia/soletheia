import 'package:application/mnemonic.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'mnemonic_exporter.g.dart';

@riverpod
MnemonicExporter mnemonicExporter(Ref ref) => const RustMnemonicExporter();
