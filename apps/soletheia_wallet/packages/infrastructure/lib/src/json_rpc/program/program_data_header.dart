import 'dart:typed_data';

import 'package:application/account.dart';

typedef ProgramDataHeader = ({
  AccountAddress owner,
  bool executable,
  Uint8List bytes,
});
