import 'package:application/nft.dart';

String nftDisplayName(Nft nft) {
  final name = nft.name?.value.trim();
  if (name != null && name.isNotEmpty) return name;
  final symbol = nft.symbol?.value.trim();
  if (symbol != null && symbol.isNotEmpty) return symbol;
  return nft.id.value.toBase58();
}
