import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/account_address_curve_checker.dart';
import '../account/account_reader.dart';
import '../token/associated_token_account_address_deriver.dart';

part 'transfer_checked_destination_resolver.g.dart';

@riverpod
TransferCheckedDestinationResolver transferCheckedDestinationResolver(Ref ref) {
  return DefaultTransferCheckedDestinationResolver(
    accountReader: ref.watch(accountReaderProvider),
    accountAddressCurveChecker: ref.watch(accountAddressCurveCheckerProvider),
    associatedTokenAccountAddressDeriver: ref.watch(
      associatedTokenAccountAddressDeriverProvider,
    ),
  );
}
