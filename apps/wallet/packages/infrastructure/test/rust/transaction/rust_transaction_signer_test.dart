import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:infrastructure/rust.dart';
import 'package:infrastructure/src/rust_bridge/application/account/account_address.dart'
    as rust;
import 'package:infrastructure/src/rust_bridge/application/storage/keypair_store_load_error.dart'
    as rust;
import 'package:infrastructure/src/rust_bridge/application/transaction/signable_transaction.dart'
    as rust;
import 'package:infrastructure/src/rust_bridge/application/transaction/signed_transaction.dart'
    as rust;
import 'package:infrastructure/src/rust_bridge/application/transaction/transaction_signer_error.dart'
    as rust;
import 'package:infrastructure/src/rust_bridge/application/transaction/transaction_signing_result.dart'
    as rust;
import 'package:infrastructure/src/rust_bridge/frb_generated.dart' as rust;

void main() {
  const TransactionSigner signer = RustTransactionSigner();
  final payer = AccountAddress(Uint8List(32)..last = 1);
  final authority = AccountAddress(Uint8List(32)..last = 2);
  final transaction = SignableTransaction(Uint8List.fromList([0x81, 2]));

  group('native bridge', () {
    setUpAll(initializeRust);
    tearDownAll(RustLib.dispose);

    test(
      'rejects malformed input or reports an unsupported platform',
      () async {
        await expectLater(
          signer.sign(transaction: transaction, signers: [payer]),
          throwsA(
            Platform.isMacOS || Platform.isIOS
                ? isA<InvalidSignableTransaction>()
                : isA<TransactionSigningUnsupported>(),
          ),
        );
      },
    );

    test('rejects an unrelated signer before loading any keys', () async {
      final draft = TransactionDraft(
        feePayer: payer,
        instructions: [
          InstructionDraft.transferSol(
            source: payer,
            destination: authority,
            amount: TransferSolAmount.fixed(Lamports(BigInt.one)),
          ),
        ],
      );
      final built = await const RustTransactionBuilder().build(
        draft: draft,
        recentBlockhash: Blockhash(Uint8List(32)..first = 9),
        config: DefaultTransactionConfigResolver().forSimulation(draft.config),
      );
      await expectLater(
        signer.sign(transaction: built.transaction, signers: [authority]),
        throwsA(isA<TransactionSignerMismatch>()),
      );
      final tampered = Uint8List.fromList(built.transaction.bytes)..last = 1;
      await expectLater(
        signer.sign(
          transaction: SignableTransaction(tampered),
          signers: [payer],
        ),
        throwsA(isA<InvalidTransactionSignature>()),
      );
    }, skip: !Platform.isMacOS && !Platform.isIOS);
  });

  group('signature mapping', () {
    late _SigningApi api;
    setUp(() {
      api = _SigningApi();
      RustLib.initMock(api: api);
    });
    tearDown(RustLib.dispose);

    test('passes the partial transaction into the next signing call', () async {
      final partial = Uint8List.fromList([0x81, 2, 1, 0]);
      final complete = Uint8List.fromList([0x81, 2, 1, 2]);
      api.result = rust.TransactionSigningResult.signable(
        rust.SignableTransaction(value: partial),
      );
      final first = await signer.sign(
        transaction: transaction,
        signers: [payer],
      );
      expect(api.transaction.value, transaction.bytes);
      expect(api.signers.single.value, payer.bytes);
      expect(
        first,
        TransactionSigningResult.signable(SignableTransaction(partial)),
      );

      api.result = rust.TransactionSigningResult.signed(
        rust.SignedTransaction(value: complete),
      );
      final second = await signer.sign(
        transaction: (first as SignableTransactionResult).transaction,
        signers: [authority],
      );
      expect(api.transaction.value, partial);
      expect(api.signers.single.value, authority.bytes);
      expect(
        second,
        TransactionSigningResult.signed(SignedTransaction(complete)),
      );
    });

    test('forwards all selected signers in order', () async {
      api.result = rust.TransactionSigningResult.signed(
        rust.SignedTransaction(value: Uint8List(128)),
      );
      await signer.sign(transaction: transaction, signers: [authority, payer]);
      expect(api.signers.map((address) => address.value), [
        authority.bytes,
        payer.bytes,
      ]);
    });

    for (final (error, matcher) in [
      (
        const rust.TransactionSignerError.alreadySigned(),
        isA<TransactionSignatureAlreadyPresent>(),
      ),
      (
        const rust.TransactionSignerError.keypairMismatch(),
        isA<TransactionSigningKeyMismatch>(),
      ),
      (
        const rust.TransactionSignerError.keypairLoad(
          rust.KeypairStoreLoadError.canceled(),
        ),
        isA<TransactionSigningCanceled>(),
      ),
      (
        const rust.TransactionSignerError.keypairLoad(
          rust.KeypairStoreLoadError.notFound(),
        ),
        isA<TransactionSigningKeyNotFound>(),
      ),
      (
        const rust.TransactionSignerError.keypairLoad(
          rust.KeypairStoreLoadError.invalidRecord(),
        ),
        isA<InvalidTransactionSigningKey>(),
      ),
      (
        const rust.TransactionSignerError.keypairLoad(
          rust.KeypairStoreLoadError.keychain(-50),
        ),
        isA<TransactionSigningKeyStorageFailure>().having(
          (e) => e.status,
          'status',
          -50,
        ),
      ),
    ]) {
      test('maps $error', () async {
        api.error = error;
        await expectLater(
          signer.sign(transaction: transaction, signers: [payer]),
          throwsA(matcher),
        );
      });
    }
  });
}

final class _SigningApi extends Fake implements rust.RustLibApi {
  late rust.SignableTransaction transaction;
  late List<rust.AccountAddress> signers;
  late rust.TransactionSigningResult result;
  rust.TransactionSignerError? error;

  @override
  Future<rust.TransactionSigningResult>
  crateApiTransactionSignTransactionSignTransaction({
    required rust.SignableTransaction transaction,
    required List<rust.AccountAddress> signers,
  }) async {
    this.transaction = transaction;
    this.signers = signers;
    if (error case final failure?) {
      throw failure;
    }
    return result;
  }
}
