import 'package:application/account.dart';
import 'package:application/inscription.dart';
import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const address = '5qbg8ACDT7xgLuMXUkXoiKU1u2KyLwMU81qPHNUsSmL4';
  final uri = Uri.https('igw.metaplex.com', '/devnet/$address');

  test('identifies the cluster and account from a gateway URI', () {
    for (final cluster in Cluster.values) {
      final reference = InscriptionReference.fromUri(
        uri.replace(path: '/${cluster.name}/$address'),
        expectedCluster: cluster,
      );
      expect(
        reference,
        InscriptionReference(
          cluster: cluster,
          address: AccountAddress.fromBase58(address),
        ),
      );
    }
  });

  test('rejects a valid Devnet reference when Mainnet is selected', () {
    expect(
      () => InscriptionReference.fromUri(uri, expectedCluster: Cluster.mainnet),
      throwsA(isA<InscriptionClusterMismatch>()),
    );
  });

  test('recognizes the gateway even when its account reference is invalid', () {
    for (final invalid in [
      uri.replace(userInfo: 'user'),
      uri.replace(port: 8888),
      uri.replace(path: '/other/$address'),
      uri.replace(path: '/devnet/123'),
      uri.replace(path: '/devnet/${'1' * 33}'),
      uri.replace(path: '/devnet/${'0' * 32}'),
      uri.replace(path: '/devnet/$address/extra'),
    ]) {
      expect(InscriptionReference.recognizes(invalid), isTrue);
      expect(
        () => InscriptionReference.fromUri(
          invalid,
          expectedCluster: Cluster.devnet,
        ),
        throwsA(isA<InvalidInscriptionUri>()),
      );
    }
  });

  test('leaves ordinary URLs and lookalike hosts to their own readers', () {
    for (final external in [
      uri.replace(host: 'example.org'),
      uri.replace(host: 'igw.metaplex.com.example.org'),
      uri.replace(scheme: 'ftp'),
    ]) {
      expect(InscriptionReference.recognizes(external), isFalse);
      expect(
        () => InscriptionReference.fromUri(
          external,
          expectedCluster: Cluster.devnet,
        ),
        throwsA(isA<InvalidInscriptionUri>()),
      );
    }
  });
}
