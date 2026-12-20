import 'package:application/inscription.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderException;

import 'retry_backoff.dart';

Duration? retryRead(int attempt, Object error) {
  if (error is! Exception ||
      error is ProviderException ||
      error is InscriptionReferenceException ||
      error is InvalidTokenOffchainMetadata ||
      error is TransferCheckedDestinationDerivationFailed ||
      error is UnsupportedTransactionVersion) {
    return null;
  }
  return RetryBackoff.delay(attempt);
}
