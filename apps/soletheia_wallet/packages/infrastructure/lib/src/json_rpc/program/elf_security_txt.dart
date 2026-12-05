import 'dart:convert';
import 'dart:typed_data';

import 'package:application/program.dart';

class ElfSecurityTxt {
  static const _begin = '=======BEGIN SECURITY.TXT V1=======';
  static const _end = '=======END SECURITY.TXT V1=======';
  static const _elfMagic = [0x7f, 0x45, 0x4c, 0x46];
  static const _maxRecordBytes = 16 * 1024;

  static ProgramSecurityTxt? read(Uint8List bytes) {
    if (bytes.length < _elfMagic.length) return null;
    for (var i = 0; i < _elfMagic.length; i++) {
      if (bytes[i] != _elfMagic[i]) return null;
    }
    // Latin-1 preserves byte offsets; only the framed payload is UTF-8.
    final binary = latin1.decode(bytes);
    var start = binary.indexOf(_begin);
    var end = -1;
    while (start >= 0) {
      final payload = start + _begin.length;
      if (end < payload) end = binary.indexOf(_end, payload);
      if (end < 0) return null;
      if (end - payload <= _maxRecordBytes) {
        final record = _readFields(Uint8List.sublistView(bytes, payload, end));
        if (record != null) return record;
      }
      start = binary.indexOf(_begin, payload);
    }
    return null;
  }

  static ProgramSecurityTxt? _readFields(Uint8List payload) {
    try {
      final fields = utf8.decode(payload).split('\x00');
      var i = fields.first.isEmpty ? 1 : 0;
      ProgramName? name;
      ProgramDescription? description;
      for (; i + 1 < fields.length; i += 2) {
        final value = fields[i + 1].trim();
        if (value.isEmpty) continue;
        switch (fields[i]) {
          case 'name':
            name = ProgramName(value);
          case 'description':
            description = ProgramDescription(value);
        }
      }
      if (name == null && description == null) return null;
      return ProgramSecurityTxt(name: name, description: description);
    } on FormatException {
      return null;
    }
  }
}
