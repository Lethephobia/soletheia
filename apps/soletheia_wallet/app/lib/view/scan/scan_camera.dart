import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../l10n.dart';
import '../receive/receive_content.dart';

class ScanCamera extends StatefulWidget {
  const ScanCamera({super.key});

  @override
  State<ScanCamera> createState() => _ScanCameraState();
}

class _ScanCameraState extends State<ScanCamera> {
  String? _result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_result case final result?) {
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
                onPressed: () {
                  setState(() => _result = null);
                },
              ),
            ],
          ),
        ),
      );
    }
    return MobileScanner(
      onDetect: (capture) {
        if (!mounted || _result != null) return;
        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue;
          if (barcode.format == BarcodeFormat.qrCode &&
              value != null &&
              value.isNotEmpty) {
            setState(() => _result = value);
            return;
          }
        }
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
