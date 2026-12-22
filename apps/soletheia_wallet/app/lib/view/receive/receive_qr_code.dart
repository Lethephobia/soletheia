import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../token.dart';

class ReceiveQrCode extends StatelessWidget {
  const ReceiveQrCode({
    super.key,
    required this.address,
    required this.token,
    required this.semanticsLabel,
  });

  final String address;
  final TokenDisplayInfo? token;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = switch (colors.brightness) {
      Brightness.dark => colors.primaryFixed,
      Brightness.light => colors.onPrimaryFixed,
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: QrImageView(
              data: address,
              size: 240,
              padding: const EdgeInsets.all(32),
              errorCorrectionLevel: QrErrorCorrectLevel.H,
              backgroundColor: colors.surfaceContainerLowest,
              eyeStyle: QrEyeStyle(
                eyeShape: QrEyeShape.circle,
                color: foreground,
              ),
              dataModuleStyle: QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.circle,
                color: foreground,
              ),
              semanticsLabel: semanticsLabel,
            ),
          ),
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceContainerLowest,
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: switch (token) {
                  null => const SolAvatar(),
                  final info => TokenAvatar(info, fallback: const SolAvatar()),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
