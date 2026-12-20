import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

class _Accounts extends Fake implements AccountReader {
  final records = <AccountAddress, Account>{};
  final batches = <Set<AccountAddress>>[];
  bool offline = false;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) async* {
    if (offline) throw AccountReadFailed(Exception());
    yield records[address];
  }

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) async* {
    batches.add(addresses);
    if (offline) throw AccountReadFailed(Exception());
    yield {for (final address in addresses) address: records[address]};
  }
}

class _Deriver implements AssociatedTokenAccountAddressDeriver {
  final addresses =
      <
        (AccountAddress, MintAccountAddress, TokenProgram),
        TokenAccountAddress
      >{};

  @override
  Future<TokenAccountAddress> derive({
    required AccountAddress wallet,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
  }) async {
    final address = addresses[(wallet, mint, tokenProgram)];
    if (address == null) {
      throw AssociatedTokenAccountAddressDerivationFailed(Exception());
    }
    return address;
  }
}

void main() {
  AccountAddress address(int n) => AccountAddress(Uint8List(32)..last = n);
  final payer = address(1);
  final owner = address(2);
  final mint = MintAccountAddress(address(3));
  final source = TokenAccountAddress(address(4));
  final ata = TokenAccountAddress(address(5));
  final other = TokenAccountAddress(address(6));
  const program = TokenProgram.token2022;
  final creation = CreateIdempotentInstructionDraft(
    funder: payer,
    wallet: owner,
    mint: mint,
    tokenProgram: program,
  );
  final transfer = TransferCheckedInstructionDraft(
    tokenProgram: program,
    mint: mint,
    authority: payer,
    source: source,
    destination: ata,
    amount: TokenAmount(BigInt.one),
    decimals: TokenDecimals(6),
  );
  final token = TokenAccount(
    lamports: Lamports(BigInt.one),
    data: AccountData(Uint8List(0)),
    address: ata,
    owner: owner,
    mint: mint,
    program: program,
    amount: TokenAmount(BigInt.zero),
    delegatedAmount: TokenAmount(BigInt.zero),
    isAssociated: true,
  );
  late _Accounts accounts;
  late TransferCheckedDestinationResolver resolver;
  setUp(() {
    accounts = _Accounts();
    final deriver = _Deriver();
    deriver.addresses[(owner, mint, program)] = ata;
    resolver = DefaultTransferCheckedDestinationResolver(
      accountReader: accounts,
      associatedTokenAccountAddressDeriver: deriver,
    );
  });

  Future<TransferCheckedDestination?> resolve(
    AccountAddress input, {
    bool asOwner = false,
    List<InstructionDraft> before = const [],
  }) async {
    return resolver
        .watch(
          input: input,
          asOwner: asOwner,
          mint: mint,
          tokenProgram: program,
          source: source,
          planned: await resolver.planned(before),
        )
        .first;
  }

  Future<InstructionIndex?> review(List<InstructionDraft> instructions) {
    return resolver.firstInvalid(
      TransactionDraft(feePayer: payer, instructions: instructions),
    );
  }

  test(
    'requires confirmation before treating a missing address as an owner',
    () async {
      expect(
        await resolve(owner),
        TransferCheckedDestination.unconfirmedOwner(owner),
      );
      expect(
        await resolve(owner, asOwner: true),
        TransferCheckedDestination.resolved(
          address: ata,
          owner: owner,
          fromOwner: true,
          requiresCreation: true,
        ),
      );
    },
  );

  test('resolves a system wallet to its existing ATA and accepts direct token addresses', () async {
    accounts.records[owner] = Account.system(
      SystemAccount(
        address: owner,
        data: token.data,
        lamports: token.lamports,
      ),
    );
    accounts.records[ata.value] = Account.data(DataAccount.token(token));
    expect(
      await resolve(owner),
      TransferCheckedDestination.resolved(
        address: ata,
        owner: owner,
        fromOwner: true,
        requiresCreation: false,
      ),
    );
    final auxiliary = token.copyWith(address: other, isAssociated: false);
    accounts.records[other.value] = Account.data(DataAccount.token(auxiliary));
    expect(
      await resolve(other.value),
      TransferCheckedDestination.resolved(
        address: other,
        owner: owner,
        fromOwner: false,
        requiresCreation: false,
      ),
    );
  });

  test('reuses the preceding create for both owner and ATA inputs', () async {
    for (final asOwner in [false, true]) {
      expect(
        await resolve(
          asOwner ? owner : ata.value,
          asOwner: asOwner,
          before: [creation],
        ),
        TransferCheckedDestination.resolved(
          address: ata,
          owner: owner,
          fromOwner: asOwner,
          requiresCreation: false,
        ),
      );
    }
  });

  test(
    'rejects self, frozen, mismatched mint, program and conflicting owner',
    () async {
      expect(await resolve(source.value), isNull);
      for (final invalid in [
        token.copyWith(frozen: true),
        token.copyWith(mint: MintAccountAddress(address(20))),
        token.copyWith(program: TokenProgram.original),
        token.copyWith(owner: payer),
      ]) {
        accounts.records[ata.value] = Account.data(DataAccount.token(invalid));
        expect(await resolve(owner, asOwner: true), isNull);
        expect(await resolve(ata.value, before: [creation]), isNull);
      }
    },
  );

  test(
    'reviews distinct destinations in one batch and observes order and removal',
    () async {
      accounts.records[other.value] = Account.data(
        DataAccount.token(token.copyWith(address: other)),
      );
      expect(
        await review([
          creation,
          transfer,
          transfer,
          transfer.copyWith(destination: other),
        ]),
        isNull,
      );
      expect(accounts.batches, [
        {ata.value, other.value},
      ]);
      expect(await review([transfer, creation]), InstructionIndex(0));
      expect(
        await review([transfer.copyWith(destination: other), transfer]),
        InstructionIndex(1),
      );
      expect(
        await review([creation, transfer, creation.copyWith(funder: owner)]),
        isNull,
      );
      accounts.records[ata.value] = Account.data(DataAccount.token(token));
      expect(await review([transfer]), isNull);
    },
  );

  test(
    'does not turn a failed read or derivation into an absent account',
    () async {
      accounts.offline = true;
      await expectLater(
        resolve(ata.value),
        throwsA(isA<TransferCheckedDestinationReadFailed>()),
      );
      await expectLater(
        review([transfer]),
        throwsA(isA<TransferCheckedDestinationReadFailed>()),
      );
      await expectLater(
        resolve(payer, asOwner: true),
        throwsA(isA<TransferCheckedDestinationDerivationFailed>()),
      );
    },
  );
}
