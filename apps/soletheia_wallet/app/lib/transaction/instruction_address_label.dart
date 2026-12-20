import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../account/account_address_avatar.dart';

class InstructionAddressLabel extends StatelessWidget {
  const InstructionAddressLabel({
    super.key,
    required this.address,
    this.avatar,
    this.semanticsLabel,
  });

  final AccountAddress address;
  final Widget? avatar;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: 16,
            child: FittedBox(
              child: avatar ?? AccountAddressAvatar(address: address),
            ),
          ),
        ),
        Expanded(
          child: Text(
            address.toBase58(),
            semanticsLabel: semanticsLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
