import 'package:material_ui/material_ui.dart';

import 'token_avatar.dart';

class SolAvatar extends StatelessWidget {
  const SolAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return const CircleAvatar(
      radius: TokenAvatar.radius,
      backgroundColor: Colors.black,
      child: Image(
        image: AssetImage('assets/solana/logomark.png'),
        width: 22,
        excludeFromSemantics: true,
      ),
    );
  }
}
