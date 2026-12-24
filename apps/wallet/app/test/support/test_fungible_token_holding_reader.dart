import 'package:application/application.dart';

abstract class TestFungibleTokenHoldingReader
    implements FungibleTokenHoldingReader {
  const TestFungibleTokenHoldingReader();

  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner);

  @override
  Stream<FungibleTokenHoldingWindow> watchByOwner(
    AccountAddress owner, {
    Stream<FungibleTokenHoldingRequest>? requests,
    FungibleTokenHoldingWindow? previous,
  }) {
    return holdingsFor(owner)
        .map((entries) => FungibleTokenHoldingWindow(entries: entries));
  }
}
