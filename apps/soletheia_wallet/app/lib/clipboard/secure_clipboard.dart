import 'package:application/clipboard.dart';
import 'package:infrastructure/clipboard.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_clipboard.g.dart';

@riverpod
SecureClipboard secureClipboard(Ref ref) => PigeonSecureClipboard();
