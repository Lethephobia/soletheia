import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../../transaction/transaction_wallet_address.dart';

class TransactionReviewAddress extends StatelessWidget {
  const TransactionReviewAddress({
    super.key,
    required this.label,
    required this.address,
    this.avatar,
    this.name,
    this.nameSuffix,
  });

  final String label;
  final AccountAddress address;
  final Widget? avatar;
  final String? name;
  final String? nameSuffix;

  @override
  Widget build(BuildContext context) {
    return TransactionWalletAddress(
      label: label,
      address: address,
      avatar: avatar,
      name: name,
      nameSuffix: nameSuffix,
      compactLabel: true,
      selectable: false,
    );
  }
}
