import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

String tokenDisplayName(MintAccountAddress address, TokenDisplayInfo info) {
  final name = info.name?.value;
  return name != null && name.trim().isNotEmpty
      ? name
      : base58.encode(address.value.bytes);
}
