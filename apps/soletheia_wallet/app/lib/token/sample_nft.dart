import 'package:material_ui/material_ui.dart';

/// Local artwork for the non-fungible token preview.
enum SampleNft {
  orbit(1, Icons.public),
  night(2, Icons.nights_stay),
  sun(3, Icons.wb_sunny),
  mountain(4, Icons.landscape);

  const SampleNft(this.edition, this.icon);

  final int edition;
  final IconData icon;
}
