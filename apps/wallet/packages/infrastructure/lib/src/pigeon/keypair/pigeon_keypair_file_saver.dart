import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/wallet_account.dart';
import 'package:flutter/services.dart' show PlatformException;

import '../../pigeon_bridge/keypair/keypair_file_api.dart';
import '../../rust_bridge/api/wallet_account/encode_keypair_json.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/keypair/keypair_json_encoder_error.dart'
    as rust;
import '../../rust_bridge/lib.dart' as rust;

final class PigeonKeypairFileSaver implements KeypairFileSaver {
  PigeonKeypairFileSaver() : _api = KeypairFileApi();

  final KeypairFileApi _api;

  @override
  Future<bool> save(AccountAddress address, PrivateKey privateKey) async {
    final Uint8List json;
    try {
      json = rust.encodeKeypairJson(
        address: rust.AccountAddress(value: rust.U8Array32(address.bytes)),
        base58: privateKey.base58,
      );
    } on rust.KeypairJsonEncoderError {
      throw const KeypairFileSaverException();
    }
    try {
      return await _api.save('${address.toBase58()}.json', json);
    } on PlatformException {
      throw const KeypairFileSaverException();
    } finally {
      json.fillRange(0, json.length, 0);
    }
  }
}
