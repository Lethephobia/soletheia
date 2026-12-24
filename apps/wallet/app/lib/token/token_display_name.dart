import 'package:application/token.dart';

String tokenDisplayName(MintAccountAddress address, TokenDisplayInfo info) {
  final name = info.name?.value;
  return name != null && name.trim().isNotEmpty
      ? name
      : address.value.toBase58();
}
