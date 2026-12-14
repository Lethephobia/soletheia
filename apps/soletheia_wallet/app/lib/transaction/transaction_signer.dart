import 'package:application/transaction.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_signer.g.dart';

@riverpod
TransactionSigner transactionSigner(Ref ref) => const RustTransactionSigner();
