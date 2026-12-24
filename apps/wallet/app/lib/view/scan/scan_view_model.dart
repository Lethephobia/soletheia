import 'package:application/account.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'scan_view_model.g.dart';

@riverpod
class ScanViewModel extends _$ScanViewModel {
  @override
  String? build() => null;

  void detect(BarcodeCapture capture) {
    if (state != null) return;
    state = _qrValue(capture);
  }

  AccountAddress? detectAddress(BarcodeCapture capture) {
    if (state != null) return null;
    final value = _qrValue(capture);
    if (value == null) return null;
    final address = AccountAddress.tryParse(value.trim());
    if (address == null) state = value;
    return address;
  }

  String? _qrValue(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (barcode.format == BarcodeFormat.qrCode &&
          value != null &&
          value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  void scanAgain() => state = null;
}
