import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_symbol.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenSymbol with _$TokenSymbol {
  const factory TokenSymbol(String value) = _TokenSymbol;
}
