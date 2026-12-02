import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class ProgramReadFailure extends StatelessWidget {
  const ProgramReadFailure({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(message),
        TextButton(
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context).programDetailRetry),
        ),
      ],
    );
  }
}
