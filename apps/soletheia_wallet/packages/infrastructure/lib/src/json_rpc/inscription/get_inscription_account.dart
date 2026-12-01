import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/inscription.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetInscriptionAccount extends JsonRpcMethod<InscriptionData?> {
  const GetInscriptionAccount(this.address) : super('getAccountInfo');

  final AccountAddress address;
  static const programId = '1NSCRfGeyo7wPUazGbaPBUsTM49e1k2aXewHGARfzSo';

  @override
  List<Object?> get params {
    return [
      address.toBase58(),
      {'encoding': 'base64', 'commitment': 'confirmed'},
    ];
  }

  @override
  InscriptionData? decodeResult(Object? json) {
    return switch (json) {
      {'value': null} => null,
      {'value': {'owner': final String owner}} when owner != programId => null,
      {'value': {'owner': programId, 'data': [final String data, 'base64']}} =>
        InscriptionData(base64Decode(data)),
      _ => throw const JsonRpcInvalidResponse(),
    };
  }
}
