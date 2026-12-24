import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/clipboard.dart';
import 'package:soletheia/mnemonic.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/nft.dart';
import 'package:soletheia/program.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/transaction.dart';
import 'package:soletheia/unit_of_work.dart';
import 'package:soletheia/vanity.dart';
import 'package:soletheia/wallet_account.dart';

import 'test_cluster_selection_store.dart';
import 'test_fungible_token_holding_reader.dart';
import 'test_network_repository.dart';
import 'test_wallet_account_selection_store.dart';

class _EmptyAccountReader implements AccountReader {
  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) => Stream.value({for (final key in addresses) key: null});

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async => null;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    return Stream.value(null);
  }
}

class _EmptyProgramSecurityTxtReader implements ProgramSecurityTxtReader {
  @override
  Future<ProgramSecurityTxt?> read(DeployedProgramAccount program) async =>
      null;
}

class _EmptyProgramIdlReader implements ProgramIdlReader {
  @override
  Stream<Map<AccountAddress, ProgramIdl?>> watchMany(
    Set<AccountAddress> programs,
  ) => Stream.value({for (final key in programs) key: null});

  @override
  Stream<ProgramIdl?> watch(AccountAddress program) => Stream.value(null);
}

class _EmptyProgramMetadataReader implements ProgramMetadataReader {
  @override
  Stream<Map<AccountAddress, ProgramMetadata>> watchMany(
    Set<AccountAddress> programs,
  ) {
    return Stream.value({});
  }
}

class _EmptyFungibleTokenHoldingReader extends TestFungibleTokenHoldingReader {
  @override
  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner) =>
      Stream.value([]);
}

class _EmptyConfirmationReader implements TransactionConfirmationReader {
  @override
  Future<TransactionConfirmation?> fetchBySignature(
    TransactionSignature signature,
  ) async {
    return null;
  }

  @override
  Stream<TransactionConfirmation?> watchBySignature(
    TransactionSignature signature,
  ) => const Stream.empty();
}

class _EmptyTransactionReader implements TransactionReader {
  @override
  Stream<Transaction?> watchBySignature(TransactionSignature signature) =>
      Stream.value(null);

  @override
  Future<Transaction?> fetchBySignature(TransactionSignature signature) async =>
      null;
}

class _EmptyHistoryReader implements TransactionHistoryReader {
  static const _empty = TransactionHistoryWindow(
    entries: [],
    hasOlder: false,
    hasNewer: false,
  );

  @override
  Future<TransactionHistoryWindow> fetchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) async => _empty;

  @override
  Stream<TransactionHistoryWindow> watchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) => Stream.value(_empty);
}

class _EmptyNftReader implements NftReader {
  @override
  Stream<List<Nft>> watchByOwner(AccountAddress owner) => Stream.value([]);
}

class _EmptyTokenRegistry implements TokenRegistry {
  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    return {};
  }
}

class _EmptySolReader implements SolBalanceReader {
  @override
  Stream<Lamports> watch(AccountAddress owner) =>
      Stream.value(Lamports(BigInt.zero));
}

class TestUnitOfWork implements UnitOfWork {
  const TestUnitOfWork();
}

class TestUnitOfWorkFactory implements UnitOfWorkFactory {
  const TestUnitOfWorkFactory();

  @override
  Future<T> run<T>(Future<T> Function(UnitOfWork uow) operation) {
    return operation(const TestUnitOfWork());
  }
}

class _TestWalletAccountKeyDeleter implements WalletAccountKeyDeleter {
  @override
  Future<void> delete(
    AccountAddress address, {
    MnemonicId? unusedMnemonic,
  }) async {}
}

class TestWalletAccountRepository implements WalletAccountRepository {
  final _changes = StreamController<List<WalletAccount>>.broadcast();
  final _walletAccounts = <AccountAddress, WalletAccount>{};

  @override
  Stream<List<WalletAccount>> watchAll() async* {
    yield _walletAccounts.values.toList();
    yield* _changes.stream;
  }

  @override
  Future<void> save(UnitOfWork uow, WalletAccount walletAccount) async {
    _walletAccounts[walletAccount.address] = walletAccount;
    _changes.add(_walletAccounts.values.toList());
  }

  @override
  Future<({MnemonicId? unusedMnemonic, bool isEmpty})> delete(
    UnitOfWork uow,
    AccountAddress address,
  ) async {
    final removed = _walletAccounts.remove(address);
    if (removed == null) throw const WalletAccountNotFoundException();
    final id = removed.mnemonicDerivation?.mnemonicId;
    _changes.add(_walletAccounts.values.toList());
    final shared = _walletAccounts.values.any(
      (walletAccount) => walletAccount.mnemonicDerivation?.mnemonicId == id,
    );
    return (
      unusedMnemonic: shared ? null : id,
      isEmpty: _walletAccounts.isEmpty,
    );
  }

  Future<void> close() => _changes.close();
}

Future<ProviderContainer> walletAccountTestContainer({
  Future<double?>? vanityRate,
  SecureClipboard? clipboard,
  MnemonicExporter? mnemonicExporter,
  PrivateKeyExporter? privateKeyExporter,
  KeypairFileSaver? keypairFileSaver,
  MnemonicWalletAccountCreator? creator,
  MnemonicWalletAccountDeriver? deriver,
  MnemonicWalletAccountKeyCreator? keyCreator,
  MnemonicWalletAccountImporter? importer,
  PrivateKeyWalletAccountImporter? privateKeyImporter,
  TestWalletAccountRepository? repository,
  SolBalanceReader Function(RpcEndpoint)? solReader,
  FungibleTokenHoldingReader Function(RpcEndpoint)? holdingReader,
  NftReader Function(RpcEndpoint)? nftReader,
  TransactionHistoryReader Function(RpcEndpoint)? historyReader,
  TransferDestinationHistoryRepository? destinationHistory,
  TransactionReader Function(RpcEndpoint)? transactionReader,
  TransactionConfirmationReader? confirmationReader,
  BlockhashReader? blockhashReader,
  TransactionBuilder? transactionBuilder,
  TransactionSimulator? transactionSimulator,
  TransactionSigner? transactionSigner,
  TransactionSender? transactionSender,
  TransactionSubmissionTracker? submissionTracker,
  AccountReader Function(RpcEndpoint)? accountReader,
  MintAccountReader? mintReader,
  TokenAccountReader? tokenAccountReader,
  AccountAddressCurveChecker? accountAddressCurveChecker,
  AssociatedTokenAccountAddressDeriver? associatedTokenAccountAddressDeriver,
  ProgramIdlReader Function(RpcEndpoint)? programIdlReader,
  ProgramIdlSearchHistoryRepository? idlHistory,
  ProgramMetadataReader Function(RpcEndpoint)? programMetadataReader,
  ProgramSecurityTxtReader? programSecurityTxtReader,
  TokenRegistry? tokenRegistry,
  TokenOffchainMetadataReader? offchainReader,
  RpcEndpointVerifier? verifier,
  WalletAccountSelectionStore? walletAccountStore,
  ClusterSelectionStore? clusterStore,
  Stream<ClusterProgress> clusterProgress = const Stream.empty(),
}) async {
  final network = TestNetworkRepository();
  addTearDown(network.close);
  final store = repository ?? TestWalletAccountRepository();
  addTearDown(store.close);
  final container = ProviderContainer.test(
    overrides: [
      if (destinationHistory != null)
        transferDestinationHistoryRepositoryProvider.overrideWithValue(
          destinationHistory,
        ),
      clusterProgressProvider.overrideWith((ref) => clusterProgress),
      vanitySearchRateProvider.overrideWith((ref) async => vanityRate),
      if (offchainReader != null)
        tokenOffchainMetadataReaderProvider.overrideWithValue(offchainReader),
      tokenRegistryProvider.overrideWithValue(
        tokenRegistry ?? _EmptyTokenRegistry(),
      ),
      solBalanceReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return solReader?.call(endpoint) ?? _EmptySolReader();
      }),
      fungibleTokenHoldingReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return holdingReader?.call(endpoint) ??
            _EmptyFungibleTokenHoldingReader();
      }),
      if (accountAddressCurveChecker != null)
        accountAddressCurveCheckerProvider.overrideWithValue(
          accountAddressCurveChecker,
        ),
      if (associatedTokenAccountAddressDeriver != null)
        associatedTokenAccountAddressDeriverProvider.overrideWithValue(
          associatedTokenAccountAddressDeriver,
        ),
      if (mintReader != null)
        mintAccountReaderProvider.overrideWithValue(mintReader),
      if (tokenAccountReader != null)
        tokenAccountReaderProvider.overrideWithValue(tokenAccountReader),
      accountReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return accountReader?.call(endpoint) ?? _EmptyAccountReader();
      }),
      programSecurityTxtReaderProvider.overrideWithValue(
        programSecurityTxtReader ?? _EmptyProgramSecurityTxtReader(),
      ),
      if (idlHistory != null)
        programIdlSearchHistoryRepositoryProvider.overrideWithValue(idlHistory),
      programIdlReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return programIdlReader?.call(endpoint) ?? _EmptyProgramIdlReader();
      }),
      programMetadataReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return programMetadataReader?.call(endpoint) ??
            _EmptyProgramMetadataReader();
      }),
      nftReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return nftReader?.call(endpoint) ?? _EmptyNftReader();
      }),
      if (blockhashReader != null)
        blockhashReaderProvider.overrideWithValue(blockhashReader),
      if (transactionBuilder != null)
        transactionBuilderProvider.overrideWithValue(transactionBuilder),
      if (transactionSigner != null)
        transactionSignerProvider.overrideWithValue(transactionSigner),
      if (transactionSender != null)
        transactionSenderProvider.overrideWithValue(transactionSender),
      if (submissionTracker != null)
        transactionSubmissionTrackerProvider.overrideWithValue(
          submissionTracker,
        ),
      if (transactionSimulator != null)
        transactionSimulatorProvider.overrideWithValue(transactionSimulator),
      transactionConfirmationReaderProvider.overrideWithValue(
        confirmationReader ?? _EmptyConfirmationReader(),
      ),
      transactionReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return transactionReader?.call(endpoint) ?? _EmptyTransactionReader();
      }),
      transactionHistoryReaderProvider.overrideWith((ref) {
        final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
        return historyReader?.call(endpoint) ?? _EmptyHistoryReader();
      }),
      if (clipboard != null)
        secureClipboardProvider.overrideWithValue(clipboard),
      if (mnemonicExporter != null)
        mnemonicExporterProvider.overrideWithValue(mnemonicExporter),
      if (keypairFileSaver != null)
        keypairFileSaverProvider.overrideWithValue(keypairFileSaver),
      if (privateKeyExporter != null)
        privateKeyExporterProvider.overrideWithValue(privateKeyExporter),
      walletAccountSelectionStoreProvider.overrideWithValue(
        walletAccountStore ?? TestWalletAccountSelectionStore(),
      ),
      clusterSelectionStoreProvider.overrideWithValue(
        clusterStore ?? TestClusterSelectionStore(),
      ),
      networkRepositoryProvider.overrideWithValue(network),
      if (verifier != null)
        rpcEndpointVerifierProvider.overrideWithValue(verifier),
      unitOfWorkFactoryProvider.overrideWithValue(
        const TestUnitOfWorkFactory(),
      ),
      walletAccountRepositoryProvider.overrideWithValue(store),
      walletAccountDeleterProvider.overrideWith((ref) {
        return DefaultWalletAccountDeleter(
          _TestWalletAccountKeyDeleter(),
          store,
          const TestUnitOfWorkFactory(),
        );
      }),
      if (importer != null)
        mnemonicWalletAccountImporterProvider.overrideWithValue(importer),
      if (privateKeyImporter != null)
        privateKeyWalletAccountImporterProvider.overrideWithValue(
          privateKeyImporter,
        ),
      if (keyCreator != null)
        mnemonicWalletAccountCreatorProvider.overrideWith((ref) {
          return DefaultMnemonicWalletAccountCreator(
            keyCreator,
            store,
            ref.watch(unitOfWorkFactoryProvider),
          );
        }),
      if (deriver != null)
        mnemonicWalletAccountDeriverProvider.overrideWithValue(deriver),
      if (creator != null)
        mnemonicWalletAccountCreatorProvider.overrideWithValue(creator),
    ],
  );
  return container;
}
