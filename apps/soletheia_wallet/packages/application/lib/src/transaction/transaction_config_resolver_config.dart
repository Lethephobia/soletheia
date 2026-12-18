import 'transaction_limit_margin.dart';

final class TransactionConfigResolverConfig {
  TransactionConfigResolverConfig({
    TransactionLimitMargin? computeUnitLimitMargin,
    TransactionLimitMargin? loadedAccountsDataSizeLimitMargin,
  }) : computeUnitLimitMargin =
           computeUnitLimitMargin ?? TransactionLimitMargin(10),
       loadedAccountsDataSizeLimitMargin =
           loadedAccountsDataSizeLimitMargin ?? TransactionLimitMargin(10);

  final TransactionLimitMargin computeUnitLimitMargin;
  final TransactionLimitMargin loadedAccountsDataSizeLimitMargin;
}
