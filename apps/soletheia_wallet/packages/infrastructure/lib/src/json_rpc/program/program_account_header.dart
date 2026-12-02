import 'dart:typed_data';

import 'package:application/account.dart';

typedef ProgramAccountHeader = ({
  int contextSlot,
  AccountAddress owner,
  bool executable,
  Uint8List bytes,
});
