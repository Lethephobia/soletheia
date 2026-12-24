import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../l10n.dart';
import 'scan_view_model.dart';

class ScanCamera extends ConsumerWidget {
  const ScanCamera({super.key, required this.addressOnly});

  final bool addressOnly;
  static const _contentWidth = 480.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(scanViewModelProvider);
    final model = ref.read(scanViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);
    if (result != null) {
      return SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _contentWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    addressOnly ? l10n.scanInvalidAddress : l10n.scanResult,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (!addressOnly) ...[
                    const SizedBox(height: 12),
                    Text(result),
                  ],
                  const SizedBox(height: 16),
                  TextButton.icon(
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(l10n.scanAgain),
                    onPressed: model.scanAgain,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return MobileScanner(
      onDetect: (capture) {
        if (!context.mounted || ModalRoute.of(context)?.isCurrent != true) {
          return;
        }
        if (addressOnly) {
          final address = model.detectAddress(capture);
          if (address != null) Navigator.of(context).pop(address);
        } else {
          model.detect(capture);
        }
      },
      errorBuilder: (context, error) {
        return SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _contentWidth),
              child: Text(
                error.errorCode == MobileScannerErrorCode.permissionDenied
                    ? l10n.scanCameraDenied
                    : l10n.scanCameraUnavailable,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }
}
