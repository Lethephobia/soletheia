import 'transaction_byte_size.dart';

enum TransactionVersion {
  legacy,
  v0,
  v1;

  TransactionByteSize get sizeLimit => switch (this) {
    legacy || v0 => TransactionByteSize(1232),
    v1 => TransactionByteSize(4096),
  };
}
