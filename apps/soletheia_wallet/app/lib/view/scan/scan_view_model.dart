import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_view_model.g.dart';

@riverpod
class ScanViewModel extends _$ScanViewModel {
  @override
  String? build() => null;

  void detect(BarcodeCapture capture) {
    if (state != null) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (barcode.format == BarcodeFormat.qrCode &&
          value != null &&
          value.isNotEmpty) {
        state = value;
        return;
      }
    }
  }

  void scanAgain() => state = null;
}
