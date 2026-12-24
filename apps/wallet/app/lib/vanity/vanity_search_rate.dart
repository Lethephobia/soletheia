import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'vanity_search_rate.g.dart';

@Riverpod(keepAlive: true)
Future<double?> vanitySearchRate(Ref ref) => measureVanitySearchRate();
