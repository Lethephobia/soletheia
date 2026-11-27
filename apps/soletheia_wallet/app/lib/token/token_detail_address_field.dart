import 'package:material_ui/material_ui.dart';

import '../account/copyable_address.dart';
import 'token_detail_field.dart';

class TokenDetailAddressField extends StatelessWidget {
  const TokenDetailAddressField({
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
    return TokenDetailField(
      label: label,
      value: CopyableAddress(
        address: address,
        copyTooltip: copyTooltip,
        copiedMessage: copiedMessage,
      ),
    );
  }
}
