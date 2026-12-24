import 'dart:convert';
import 'dart:typed_data';

enum PmpSeed {
  security('security'),
  idl('idl');

  const PmpSeed(this._value);

  final String _value;

  Uint8List get bytes => Uint8List(16)..setAll(0, utf8.encode(_value));
}
