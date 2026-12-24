import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final owner = AccountAddress(Uint8List(32)..last = 1);
  final mint = MintAccount(
    address: MintAccountAddress(AccountAddress(Uint8List(32)..last = 2)),
    program: TokenProgram.token2022,
    lamports: Lamports(BigInt.zero),
    data: AccountData(Uint8List(0)),
    supply: TokenAmount(BigInt.one),
    decimals: TokenDecimals(6),
  );
  final token = TokenAccount(
    address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = 3)),
    program: mint.program,
    mint: mint.address,
    owner: owner,
    amount: mint.supply,
    lamports: mint.lamports,
    data: mint.data,
    delegatedAmount: TokenAmount(BigInt.zero),
    isAssociated: true,
  );

  test('non-transferable tokens can be burned before closing', () {
    final restricted = mint.copyWith(
      extensions: const [
        MintExtension.known(MintExtensionType.nonTransferable),
      ],
    );
    expect(token.canTransferBeforeClose(restricted), isFalse);
    expect(token.canBurnBeforeClose(restricted), isTrue);
  });

  test('a separate close authority does not prevent standalone burns', () {
    final account = token.copyWith(closeAuthority: mint.address.value);
    expect(account.canBurn(mint), isTrue);
    expect(account.canBurnBeforeClose(mint), isFalse);
    expect(account.canTransferBeforeClose(mint), isFalse);
  });

  test('only offers a standard burn when the owner can perform it', () {
    expect(token.canBurnBeforeClose(mint), isTrue);
    for (final candidate in [
      token.copyWith(frozen: true),
      token.copyWith(isNative: Lamports(BigInt.one)),
      token.copyWith(program: TokenProgram.original),
      token.copyWith(mint: MintAccountAddress(owner)),
    ]) {
      expect(candidate.canBurn(mint), isFalse);
      expect(candidate.canBurnBeforeClose(mint), isFalse);
    }
    expect(token.canBurnBeforeClose(null), isFalse);
    for (final extension in [
      const MintExtension.known(MintExtensionType.permissionedBurn),
      MintExtension.known(
        MintExtensionType.permissionedBurn,
        value: MintExtensionValue.permissionedBurn(owner),
      ),
      const MintExtension.known(
        MintExtensionType.pausable,
        value: MintExtensionValue.pausable(paused: true),
      ),
    ]) {
      expect(
        token.canBurnBeforeClose(mint.copyWith(extensions: [extension])),
        isFalse,
      );
    }
    expect(
      token.canBurnBeforeClose(
        mint.copyWith(
          extensions: const [
            MintExtension.known(
              MintExtensionType.permissionedBurn,
              value: MintExtensionValue.permissionedBurn(null),
            ),
            MintExtension.known(
              MintExtensionType.pausable,
              value: MintExtensionValue.pausable(paused: false),
            ),
          ],
        ),
      ),
      isTrue,
    );
  });
}
