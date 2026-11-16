import 'package:freezed_annotation/freezed_annotation.dart';

import 'lamports.dart';

part 'sol.freezed.dart';

@Freezed(copyWith: false)
sealed class Sol with _$Sol {
  const factory Sol(Lamports lamports) = _Sol;
}
