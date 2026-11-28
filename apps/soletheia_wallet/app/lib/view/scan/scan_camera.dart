import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../l10n.dart';
import '../receive/receive_content.dart';
import 'scan_view_model.dart';

class ScanCamera extends ConsumerWidget {
  const ScanCamera({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(scanViewModelProvider);
    final model = ref.read(scanViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);
    if (result != null) {
      return ReceiveContent(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.receiveScanResult,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SelectableText(result),
              const SizedBox(height: 16),
              TextButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(l10n.receiveScanAgain),
                onPressed: model.scanAgain,
              ),
            ],
          ),
        ),
      );
    }
    return MobileScanner(
      onDetect: (capture) {
        if (context.mounted) model.detect(capture);
      },
      errorBuilder: (context, error) {
        return ReceiveContent(
          child: Text(
            error.errorCode == MobileScannerErrorCode.permissionDenied
                ? l10n.receiveCameraDenied
                : l10n.receiveCameraUnavailable,
          ),
        );
      },
    );
  }
}
