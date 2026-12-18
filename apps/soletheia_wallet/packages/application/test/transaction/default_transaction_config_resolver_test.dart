import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final TransactionConfigResolver resolver = DefaultTransactionConfigResolver();
  const automatic = TransactionConfigDraft();
  final computeLimit = ComputeUnits(BigInt.from(200000));
  final dataLimit = TransactionByteSize(4096);
  final heap = TransactionByteSize(65536);
  final priority = Lamports(BigInt.from(500));
  final maxUnits = ComputeUnits(BigInt.from(1400000));
  final maxData = TransactionByteSize(64 * 1024 * 1024);

  TransactionSimulation simulation({int? units, int? bytes}) {
    return TransactionSimulation(
      contextSlot: Slot(1),
      err: null,
      unitsConsumed: units == null ? null : ComputeUnits(BigInt.from(units)),
      loadedAccountsDataSize: bytes == null ? null : TransactionByteSize(bytes),
    );
  }

  test('reserves the full initial budget only for automatic limits', () {
    expect(
      resolver.forSimulation(automatic),
      TransactionConfig(
        computeUnitLimit: maxUnits,
        loadedAccountsDataSizeLimit: maxData,
      ),
    );
    final draft = TransactionConfigDraft(
      computeUnitLimit: ComputeUnitLimit.fixed(computeLimit),
      heapSize: heap,
      priorityFee: priority,
    );
    expect(
      resolver.forSimulation(draft),
      TransactionConfig(
        computeUnitLimit: computeLimit,
        loadedAccountsDataSizeLimit: maxData,
        heapSize: heap,
        priorityFee: priority,
      ),
    );
    expect(
      resolver.resolve(draft, simulation: simulation(bytes: 101)),
      TransactionConfig(
        computeUnitLimit: computeLimit,
        loadedAccountsDataSizeLimit: TransactionByteSize(112),
        heapSize: heap,
        priorityFee: priority,
      ),
    );
  });

  test('preserves a fixed data limit when only CU usage is reported', () {
    final draft = TransactionConfigDraft(
      loadedAccountsDataSizeLimit: LoadedAccountsDataSizeLimit.fixed(dataLimit),
    );
    expect(
      resolver.forSimulation(draft),
      TransactionConfig(
        computeUnitLimit: maxUnits,
        loadedAccountsDataSizeLimit: dataLimit,
      ),
    );
    expect(
      resolver.resolve(draft, simulation: simulation(units: 101)),
      TransactionConfig(
        computeUnitLimit: ComputeUnits(BigInt.from(112)),
        loadedAccountsDataSizeLimit: dataLimit,
      ),
    );
  });

  test('fixed limits require no measurements and receive no margin', () {
    final draft = TransactionConfigDraft(
      computeUnitLimit: ComputeUnitLimit.fixed(computeLimit),
      loadedAccountsDataSizeLimit: LoadedAccountsDataSizeLimit.fixed(dataLimit),
      heapSize: heap,
      priorityFee: priority,
    );
    final expected = TransactionConfig(
      computeUnitLimit: computeLimit,
      loadedAccountsDataSizeLimit: dataLimit,
      heapSize: heap,
      priorityFee: priority,
    );
    expect(resolver.forSimulation(draft), expected);
    expect(resolver.resolve(draft, simulation: simulation()), expected);
    expect(
      resolver.resolve(draft, simulation: simulation(units: 1, bytes: 1)),
      expected,
    );
  });

  test(
    'adds ten percent with integer ceiling and leaves optional values unset',
    () {
      expect(
        resolver.resolve(
          automatic,
          simulation: simulation(units: 1000, bytes: 999),
        ),
        TransactionConfig(
          computeUnitLimit: ComputeUnits(BigInt.from(1100)),
          loadedAccountsDataSizeLimit: TransactionByteSize(1099),
        ),
      );
    },
  );

  test('bounds automatic limits at both ends without overflowing', () {
    expect(
      resolver.resolve(automatic, simulation: simulation(units: 0, bytes: 0)),
      TransactionConfig(
        computeUnitLimit: ComputeUnits(BigInt.one),
        loadedAccountsDataSizeLimit: TransactionByteSize(1),
      ),
    );
    for (final result in [
      simulation(units: 1399999, bytes: maxData.value - 1),
      TransactionSimulation(
        contextSlot: Slot(1),
        err: null,
        unitsConsumed: ComputeUnits((BigInt.one << 64) - BigInt.one),
        loadedAccountsDataSize: TransactionByteSize(0xffffffff),
      ),
    ]) {
      expect(
        resolver.resolve(automatic, simulation: result),
        resolver.forSimulation(automatic),
      );
    }
  });

  test('accepts separate margins, including zero', () {
    final custom = DefaultTransactionConfigResolver(
      config: TransactionConfigResolverConfig(
        computeUnitLimitMargin: TransactionLimitMargin(0),
        loadedAccountsDataSizeLimitMargin: TransactionLimitMargin(25),
      ),
    );
    expect(
      custom.resolve(automatic, simulation: simulation(units: 101, bytes: 101)),
      TransactionConfig(
        computeUnitLimit: ComputeUnits(BigInt.from(101)),
        loadedAccountsDataSizeLimit: TransactionByteSize(127),
      ),
    );
    expect(
      () => TransactionLimitMargin(-1),
      throwsA(isA<NegativeTransactionLimitMargin>()),
    );
  });

  test('reports the missing measurement for each automatic limit', () {
    expect(
      () => resolver.resolve(automatic, simulation: simulation(bytes: 100)),
      throwsA(isA<MissingUnitsConsumed>()),
    );
    expect(
      () => resolver.resolve(automatic, simulation: simulation(units: 100)),
      throwsA(isA<MissingLoadedAccountsDataSize>()),
    );
  });

  test(
    'preserves the execution error instead of using partial measurements',
    () {
      const error = TransactionExecutionError.transaction('AccountNotFound');
      final failed = TransactionSimulation(
        contextSlot: Slot(1),
        err: error,
        unitsConsumed: ComputeUnits(BigInt.from(50)),
        loadedAccountsDataSize: TransactionByteSize(100),
      );
      expect(
        () => resolver.resolve(automatic, simulation: failed),
        throwsA(
          isA<TransactionConfigSimulationFailed>().having(
            (e) => e.error,
            'error',
            error,
          ),
        ),
      );
    },
  );
}
