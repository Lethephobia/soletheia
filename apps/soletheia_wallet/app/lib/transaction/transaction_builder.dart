import 'package:application/transaction.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'transaction_builder.g.dart';

@riverpod
TransactionBuilder transactionBuilder(Ref ref) =>
    const RustTransactionBuilder();
