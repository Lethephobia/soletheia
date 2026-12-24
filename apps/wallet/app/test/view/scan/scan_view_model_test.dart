import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:soletheia/view/scan/scan_view_model.dart';

void main() {
  test('keeps the first non-empty QR value until scanning again', () {
    final container = ProviderContainer.test();
    final result = container.listen(scanViewModelProvider, (_, _) {});
    final model = container.read(scanViewModelProvider.notifier);
    const first = BarcodeCapture(
      barcodes: [
        Barcode(format: BarcodeFormat.code128, rawValue: 'barcode'),
        Barcode(format: BarcodeFormat.qrCode, rawValue: ''),
        Barcode(format: BarcodeFormat.qrCode, rawValue: 'first'),
      ],
    );
    const next = BarcodeCapture(
      barcodes: [Barcode(format: BarcodeFormat.qrCode, rawValue: 'next')],
    );
    model.detect(first);
    model.detect(next);
    expect(result.read(), 'first');
    model.scanAgain();
    expect(result.read(), isNull);
    model.detect(next);
    expect(result.read(), 'next');
  });
}
