import 'package:material_ui/material_ui.dart';

import 'address_copy_button.dart';

class CopyableAddress extends StatelessWidget {
  const CopyableAddress({
    super.key,
    required this.address,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));
  static const _padding = EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4);
  static const _spacing = 4.0;

  final String address;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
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
    );
  }
}
