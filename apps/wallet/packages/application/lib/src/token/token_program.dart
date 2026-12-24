import '../account/account_address.dart';

enum TokenProgram {
  original('TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA'),
  token2022('TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb');

  const TokenProgram(this.programId);

  final String programId;

  static final _addresses = {
    for (final program in values)
      program: AccountAddress.fromBase58(program.programId),
  };

  AccountAddress get address => _addresses[this]!;
}
