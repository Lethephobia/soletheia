import 'package:application/application.dart';

class TestMintAccountReader implements MintAccountReader {
  const TestMintAccountReader(this._watch);

  final Stream<Map<MintAccountAddress, MintAccount>> Function(
    Set<MintAccountAddress>,
  )
  _watch;

  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) => _watch(mints);
}
