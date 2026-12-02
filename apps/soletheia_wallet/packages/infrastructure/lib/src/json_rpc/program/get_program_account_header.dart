import 'dart:convert';

import 'package:application/account.dart';

import '../json_rpc_account_watch.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'program_account_header.dart';

class GetProgramAccountHeader extends JsonRpcMethod<ProgramAccountHeader?> {
  const GetProgramAccountHeader(this.address, this.minContextSlot)
    : super('getAccountInfo');

  final String address;
  final int minContextSlot;
  // Loader v3 ProgramData has the largest header. The executable follows it.
  static const _headerLength = 45;

  @override
  List<Object?> get params {
    return [
      address,
      {
        'encoding': 'base64',
        'commitment': JsonRpcAccountWatch.commitment,
        'dataSlice': {'offset': 0, 'length': _headerLength},
        'minContextSlot': minContextSlot,
      },
    ];
  }

  @override
  ProgramAccountHeader? decodeResult(Object? json) {
    if (json case {'value': null}) return null;
    if (json case {
      'context': {'slot': final int slot},
      'value': {
        'owner': final String owner,
        'executable': final bool executable,
        'data': [final String encoded, 'base64'],
      },
    }) {
      return (
        contextSlot: slot,
        owner: AccountAddress.fromBase58(owner),
        executable: executable,
        bytes: base64Decode(encoded),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
