import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

String tokenDisplayName(MintAccount mint) {
  final name = mint.metadata?.name.value;
  return name != null && name.isNotEmpty
      ? name
      : base58.encode(mint.address.value.bytes);
}
