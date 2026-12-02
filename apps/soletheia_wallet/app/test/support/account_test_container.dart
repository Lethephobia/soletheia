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

import 'test_account_selection_store.dart';
import 'test_cluster_selection_store.dart';
import 'test_network_repository.dart';

class _EmptyProgramAccountReader implements ProgramAccountReader {
  @override
  Stream<ProgramAccount?> watchByAddress(AccountAddress address) {
    return Stream.value(null);
  }
}

class _EmptyProgramMetadataReader implements ProgramMetadataReader {
  @override
  Stream<Map<AccountAddress, ProgramMetadata>> watchMany(
    Set<AccountAddress> programs,
  ) {
    return Stream.value({});
  }
}

class _EmptyFungibleTokenHoldingReader implements FungibleTokenHoldingReader {
  @override
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner) =>
      Stream.value([]);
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

class _TestAccountKeyDeleter implements AccountKeyDeleter {
  @override
  Future<void> delete(
    AccountAddress address, {
    MnemonicId? unusedMnemonic,
  }) async {}
}

class TestAccountRepository implements AccountRepository {
  final _changes = StreamController<List<Account>>.broadcast();
  final _accounts = <AccountAddress, Account>{};

  @override
  Stream<List<Account>> watchAll() async* {
    yield _accounts.values.toList();
    yield* _changes.stream;
  }

  @override
  Future<void> save(UnitOfWork uow, Account account) async {
    _accounts[account.address] = account;
    _changes.add(_accounts.values.toList());
  }

  @override
  Future<({MnemonicId? unusedMnemonic, bool isEmpty})> delete(
    UnitOfWork uow,
    AccountAddress address,
  ) async {
    final removed = _accounts.remove(address);
    if (removed == null) throw const AccountNotFoundException();
    final id = removed.mnemonicDerivation?.mnemonicId;
    _changes.add(_accounts.values.toList());
    final shared = _accounts.values.any(
      (account) => account.mnemonicDerivation?.mnemonicId == id,
    );
    return (unusedMnemonic: shared ? null : id, isEmpty: _accounts.isEmpty);
  }

  Future<void> close() => _changes.close();
}

Future<ProviderContainer> accountTestContainer({
  Future<double?>? vanityRate,
  SecureClipboard? clipboard,
  MnemonicExporter? mnemonicExporter,
  PrivateKeyExporter? privateKeyExporter,
  KeypairFileSaver? keypairFileSaver,
  MnemonicAccountCreator? creator,
  MnemonicAccountDeriver? deriver,
  MnemonicAccountKeyCreator? keyCreator,
  MnemonicAccountImporter? importer,
  PrivateKeyAccountImporter? privateKeyImporter,
  TestAccountRepository? repository,
  SolBalanceReader Function(RpcEndpoint)? solReader,
  FungibleTokenHoldingReader Function(RpcEndpoint)? holdingReader,
  NftReader Function(RpcEndpoint)? nftReader,
  TransactionHistoryReader Function(RpcEndpoint)? historyReader,
  ProgramAccountReader Function(RpcEndpoint)? programAccountReader,
  ProgramMetadataReader Function(RpcEndpoint)? programMetadataReader,
  TokenRegistry? tokenRegistry,
  TokenOffchainMetadataReader? offchainReader,
  RpcEndpointVerifier? verifier,
  AccountSelectionStore? accountStore,
  ClusterSelectionStore? clusterStore,
}) async {
  final network = TestNetworkRepository();
  addTearDown(network.close);
  final store = repository ?? TestAccountRepository();
  addTearDown(store.close);
  final container = ProviderContainer.test(
    overrides: [
      vanitySearchRateProvider.overrideWith((ref) async => vanityRate),
      if (offchainReader != null)
        tokenOffchainMetadataReaderProvider.overrideWith(
          (ref, cluster) => offchainReader,
        ),
      tokenRegistryProvider.overrideWithValue(
        tokenRegistry ?? _EmptyTokenRegistry(),
      ),
      solBalanceReaderProvider.overrideWith(
        (ref, endpoint) => solReader?.call(endpoint) ?? _EmptySolReader(),
      ),
      fungibleTokenHoldingReaderProvider.overrideWith(
        (ref, endpoint) =>
            holdingReader?.call(endpoint) ?? _EmptyFungibleTokenHoldingReader(),
      ),
      programAccountReaderProvider.overrideWith((ref, endpoint) {
        return programAccountReader?.call(endpoint) ??
            _EmptyProgramAccountReader();
      }),
      programMetadataReaderProvider.overrideWith((ref, endpoint) {
        return programMetadataReader?.call(endpoint) ??
            _EmptyProgramMetadataReader();
      }),
      nftReaderProvider.overrideWith(
        (ref, endpoint) => nftReader?.call(endpoint) ?? _EmptyNftReader(),
      ),
      transactionHistoryReaderProvider.overrideWith((ref, endpoint) {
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
      accountSelectionStoreProvider.overrideWithValue(
        accountStore ?? TestAccountSelectionStore(),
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
      accountRepositoryProvider.overrideWithValue(store),
      accountDeleterProvider.overrideWith((ref) {
        return DefaultAccountDeleter(
          _TestAccountKeyDeleter(),
          store,
          const TestUnitOfWorkFactory(),
        );
      }),
      if (importer != null)
        mnemonicAccountImporterProvider.overrideWithValue(importer),
      if (privateKeyImporter != null)
        privateKeyAccountImporterProvider.overrideWithValue(privateKeyImporter),
      if (keyCreator != null)
        mnemonicAccountCreatorProvider.overrideWith((ref) {
          return DefaultMnemonicAccountCreator(
            keyCreator,
            store,
            ref.watch(unitOfWorkFactoryProvider),
          );
        }),
      if (deriver != null)
        mnemonicAccountDeriverProvider.overrideWithValue(deriver),
      if (creator != null)
        mnemonicAccountCreatorProvider.overrideWithValue(creator),
    ],
  );
  return container;
}
