import 'package:material_ui/material_ui.dart';

import '../../account/copyable_address.dart';
import 'mint_detail_field.dart';

class MintDetailAddressField extends StatelessWidget {
  const MintDetailAddressField({
    super.key,
    required this.label,
    required this.address,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  final String label;
  final String address;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return MintDetailField(
      label: label,
      value: CopyableAddress(
        address: address,
        copyTooltip: copyTooltip,
        copiedMessage: copiedMessage,
      ),
    );
  }
}
