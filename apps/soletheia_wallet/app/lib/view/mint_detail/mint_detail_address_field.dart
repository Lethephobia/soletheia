import 'package:material_ui/material_ui.dart';

import '../../account/address_copy_button.dart';
import 'mint_detail_field.dart';

class MintDetailAddressField extends StatelessWidget {
  const MintDetailAddressField({
    super.key,
    required this.label,
    required this.address,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));
  static const _padding = EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4);
  static const _spacing = 4.0;

  final String label;
  final String address;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return MintDetailField(
      label: label,
      value: Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: _radius,
        textStyle: DefaultTextStyle.of(context).style,
        child: Padding(
          padding: _padding,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _spacing,
            children: [
              Flexible(child: Text(address)),
              AddressCopyButton(
                address: address,
                tooltip: copyTooltip,
                copiedMessage: copiedMessage,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
