import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

TokenHolding? tokenDisplayedHolding(List<TokenHolding> tokens, String? mint) {
  if (mint == null) return tokens.firstOrNull;
  return tokens
      .where(
        (token) => base58.encode(token.mintAccount.address.value.bytes) == mint,
      )
      .firstOrNull;
}
