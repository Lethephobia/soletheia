import '../account/account_address.dart';
import 'token_portfolio.dart';

abstract interface class TokenPortfolioReader {
  Stream<TokenPortfolio> watch(AccountAddress owner);
}
