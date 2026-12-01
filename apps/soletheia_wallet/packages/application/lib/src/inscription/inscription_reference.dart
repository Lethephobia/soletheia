import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../account/account_address_exception.dart';
import '../network/cluster.dart';
import 'inscription_reference_exception.dart';

part 'inscription_reference.freezed.dart';

@Freezed(copyWith: false)
sealed class InscriptionReference with _$InscriptionReference {
  const factory InscriptionReference({
    required Cluster cluster,
    required AccountAddress address,
  }) = _InscriptionReference;

  factory InscriptionReference.fromUri(
    Uri uri, {
    required Cluster expectedCluster,
  }) {
    final segments = uri.pathSegments;
    if (!recognizes(uri) ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        segments.length != 2 ||
        !_addressPattern.hasMatch(segments.last)) {
      throw const InvalidInscriptionUri();
    }
    final cluster = Cluster.values.asNameMap()[segments.first];
    if (cluster == null) throw const InvalidInscriptionUri();
    if (cluster != expectedCluster) throw const InscriptionClusterMismatch();
    try {
      return InscriptionReference(
        cluster: cluster,
        address: AccountAddress.fromBase58(segments.last),
      );
    } on AccountAddressException {
      throw const InvalidInscriptionUri();
    }
  }

  static final _addressPattern = RegExp(r'^[1-9A-HJ-NP-Za-km-z]{32,44}$');

  /// Recognizes gateway URLs even if their inscription path is invalid.
  static bool recognizes(Uri uri) {
    return (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host == 'igw.metaplex.com';
  }
}
