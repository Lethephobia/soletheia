import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/mint_detail/mint_detail_group.dart';
import 'package:soletheia/view/token_holding_detail/mint_detail_tile.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _Holdings implements FungibleTokenHoldingReader {
  const _Holdings(this.mint);

  final MintAccount mint;

  @override
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner) {
    return Stream.value([
      FungibleTokenHolding(mintAccount: mint, accounts: const []),
    ]);
  }
}

void main() {
  final mint = MintAccount(
    lamports: Lamports(BigInt.zero),
    data: AccountData(Uint8List(0)),
    address: MintAccountAddress(AccountAddress(Uint8List(32)..last = 1)),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
  );

  final transferFeeConfig = MintExtension.known(
    MintExtensionType.transferFeeConfig,
    value: MintExtensionValue.transferFeeConfig(
      transferFeeConfigAuthority: mint.address.value,
      withdrawWithheldAuthority: null,
      withheldAmount: TokenAmount(BigInt.from(123401)),
      olderTransferFee: TransferFee(
        epoch: Epoch(BigInt.zero),
        maximumFee: TokenAmount(BigInt.from(200)),
        transferFeeBasisPoints: TransferFeeBasisPoints(10),
      ),
      newerTransferFee: TransferFee(
        epoch: Epoch(BigInt.one),
        maximumFee: TokenAmount(BigInt.from(345)),
        transferFeeBasisPoints: TransferFeeBasisPoints(25),
      ),
    ),
  );

  Future<void> showMint(
    WidgetTester tester,
    MintAccount account, {
    Stream<ClusterProgress> progress = const Stream.empty(),
  }) async {
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(
      repository: repository,
      holdingReader: (_) => _Holdings(account),
      clusterProgress: progress,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.byType(TokenBalanceTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MintDetailTile));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      160,
      scrollable: find.descendant(
        of: find.byType(MintDetailView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows confidential mint settings and the non-transferable marker',
    (tester) async {
      final authority = AccountAddress(Uint8List(32)..first = 1);
      final auditor = ElGamalPubkey(Uint8List(32)..first = 2);
      final supply = ElGamalCiphertext(Uint8List(64)..first = 3);
      final decryptable = AeCiphertext(Uint8List(36)..first = 4);
      final key = ElGamalPubkey(Uint8List(32)..first = 5);
      final burn = ElGamalCiphertext(Uint8List(64)..first = 6);
      await showMint(
        tester,
        mint.copyWith(
          extensions: [
            MintExtension.known(
              MintExtensionType.confidentialTransferMint,
              value: MintExtensionValue.confidentialTransferMint(
                authority: authority,
                autoApproveNewAccounts: false,
                auditorElgamalPubkey: auditor,
              ),
            ),
            MintExtension.known(
              MintExtensionType.confidentialMintBurn,
              value: MintExtensionValue.confidentialMintBurn(
                confidentialSupply: supply,
                decryptableSupply: decryptable,
                supplyElgamalPubkey: key,
                pendingBurn: burn,
              ),
            ),
            const MintExtension.known(
              MintExtensionType.nonTransferable,
              value: MintExtensionValue.nonTransferable(),
            ),
          ],
        ),
      );
      final transfer = find.widgetWithText(
        MintDetailGroup,
        'Confidential transfer mint',
      );
      await scrollTo(tester, transfer);
      expect(
        tester
            .widget<AccountListTile>(
              find.descendant(
                of: transfer,
                matching: find.byType(AccountListTile),
              ),
            )
            .address,
        authority,
      );
      for (final (label, encoded) in [
        ('Auditor ElGamal public key', auditor.toBase64()),
        ('Confidential supply', supply.toBase64()),
        ('Decryptable supply', decryptable.toBase64()),
        ('Supply ElGamal public key', key.toBase64()),
        ('Pending burn', burn.toBase64()),
      ]) {
        final field = find.widgetWithText(TokenDetailField, label);
        await scrollTo(tester, field);
        expect(
          find.descendant(of: field, matching: find.text(encoded)),
          findsOneWidget,
        );
      }
      final marker = find.widgetWithText(MintDetailGroup, 'Non transferable');
      await scrollTo(tester, marker);
      expect(tester.widget<MintDetailGroup>(marker).child, isNull);
    },
  );

  testWidgets('shows mint extensions with their on-chain settings', (
    tester,
  ) async {
    await showMint(
      tester,
      mint.copyWith(
        decimals: TokenDecimals(2),
        metadata: TokenMetadata(
          name: const TokenName('Reed'),
          symbol: const TokenSymbol('REED'),
          source: TokenMetadataSource.metadataPointer(
            address: mint.address.value,
            owner: AccountAddress.fromBase58(mint.program.programId),
          ),
          additionalMetadata: TokenAdditionalMetadata({
            'website': 'Raw on-chain value',
          }),
        ),
        extensions: [
          MintExtension.known(
            MintExtensionType.metadataPointer,
            value: MintExtensionValue.metadataPointer(
              metadataAddress: mint.address.value,
            ),
          ),
          MintExtension.known(
            MintExtensionType.tokenMetadata,
            value: MintExtensionValue.tokenMetadata(
              const TokenName('Reed'),
              const TokenSymbol('REED'),
              null,
              additionalMetadata: TokenAdditionalMetadata({
                'website': 'Raw on-chain value',
              }),
            ),
          ),
          transferFeeConfig,
          MintExtension.unknown(MintExtensionTypeId(300)),
        ],
      ),
    );
    await scrollTo(tester, find.text('Unknown extension #300'));
    expect(find.text('Extensions'), findsNothing);
    expect(find.text('Metadata'), findsNothing);
    expect(find.text('Metadata pointer'), findsOneWidget);
    expect(find.text('Token metadata'), findsOneWidget);
    expect(find.text('Reed · REED'), findsOneWidget);
    Finder group(String heading) {
      final group = find.widgetWithText(MintDetailGroup, heading);
      expect(group, findsOneWidget);
      return group;
    }

    final schedules = group('Transfer fee config');
    for (final text in [
      '0.25% (25 bps)',
      'Newer · From epoch 1 · Max 3.45 REED',
      '0.1% (10 bps)',
      'Older · From epoch 0 · Max 2 REED',
    ]) {
      expect(
        find.descendant(of: schedules, matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: schedules, matching: find.byType(MintDetailGroup)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: group('Withheld transfer fees'),
        matching: find.text('1,234.01 REED'),
      ),
      findsOneWidget,
    );
    final authority = find.descendant(
      of: group('Transfer fee config authority'),
      matching: find.byType(AccountListTile),
    );
    expect(
      tester.widget<AccountListTile>(authority).address,
      mint.address.value,
    );
    expect(
      find.descendant(
        of: group('Transfer fee withdrawal authority'),
        matching: find.text('Not set'),
      ),
      findsOneWidget,
    );
    expect(find.text('website'), findsOneWidget);
    expect(find.text('Raw on-chain value'), findsOneWidget);
    expect(find.text('Project metadata'), findsNothing);
    final tile = find.widgetWithText(ListTile, 'Metadata account');
    expect(tile, findsOneWidget);
    expect(
      find.descendant(
        of: tile,
        matching: find.text(mint.address.value.toBase58()),
      ),
      findsOneWidget,
    );
    await Scrollable.ensureVisible(tester.element(tile), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(MetadataAccountDetailView), findsOneWidget);
    expect(find.byTooltip('Copy metadata account address'), findsOneWidget);
  });

  testWidgets(
    'updates the active and scheduled fees across the epoch boundary and recovers after an error',
    (tester) async {
      final progress = StreamController<ClusterProgress>();
      addTearDown(progress.close);
      await showMint(
        tester,
        mint.copyWith(
          decimals: TokenDecimals(2),
          extensions: [transferFeeConfig],
        ),
        progress: progress.stream,
      );
      await scrollTo(tester, find.text('Transfer fee config'));

      Future<void> notifySlot(int slot) async {
        progress.add(
          ClusterProgress(
            epochInfo: EpochInfo(
              epoch: Epoch(BigInt.zero),
              absoluteSlot: Slot(30),
              slotIndex: SlotIndex(30),
              slotsInEpoch: SlotCount(32),
              blockHeight: BlockHeight(BigInt.from(29)),
              transactionCount: null,
            ),
            epochSchedule: EpochSchedule(
              slotsPerEpoch: SlotCount(32),
              leaderScheduleSlotOffset: SlotCount(32),
              warmup: false,
              firstNormalEpoch: Epoch(BigInt.zero),
              firstNormalSlot: Slot(0),
            ),
            slotInfo: SlotInfo(
              slot: Slot(slot),
              parent: Slot(slot - 1),
              root: Slot(0),
            ),
            slotLeaders: const {},
          ),
        );
        await tester.pumpAndSettle();
      }

      final newer = find.text('Newer · From epoch 1 · Max 3.45');
      final older = find.text('Older · From epoch 0 · Max 2');
      final currentOld = find.text('Current · From epoch 0 · Max 2');
      final activeFee = find.text('From epoch 1 · Max 3.45');
      final heading = find.text('Transfer fee config');
      final headingWithEpoch = find.text('Transfer fee config · Epoch 0');
      final scheduled = find.text('Scheduled · From epoch 1 · Max 3.45');
      expect(heading, findsOneWidget);
      expect(newer, findsOneWidget);
      expect(older, findsOneWidget);

      await notifySlot(31);
      expect(headingWithEpoch, findsOneWidget);
      expect(currentOld, findsOneWidget);
      expect(scheduled, findsOneWidget);
      expect(
        tester.getTopLeft(currentOld).dy,
        lessThan(tester.getTopLeft(scheduled).dy),
      );
      expect(newer, findsNothing);
      expect(older, findsNothing);

      await notifySlot(32);
      expect(heading, findsOneWidget);
      expect(headingWithEpoch, findsNothing);
      expect(activeFee, findsOneWidget);
      expect(find.textContaining('Current ·'), findsNothing);
      expect(scheduled, findsNothing);
      expect(find.text('0.1% (10 bps)'), findsNothing);

      progress.addError(const ClusterProgressReadFailed());
      await tester.pumpAndSettle();
      expect(heading, findsOneWidget);
      expect(activeFee, findsNothing);
      expect(newer, findsOneWidget);
      expect(older, findsOneWidget);

      await notifySlot(64);
      expect(heading, findsOneWidget);
      expect(activeFee, findsOneWidget);
      expect(scheduled, findsNothing);
      expect(older, findsNothing);
      expect(newer, findsNothing);
    },
  );

  testWidgets(
    'keeps an unset pointer separate from a Metaplex metadata account',
    (tester) async {
      final pda = AccountAddress(Uint8List(32)..last = 4);
      await showMint(
        tester,
        mint.copyWith(
          metadata: TokenMetadata(
            name: const TokenName('Reed'),
            symbol: const TokenSymbol('REED'),
            source: TokenMetadataSource.metaplex(
              address: pda,
              owner: AccountAddress.fromBase58(
                TokenMetadataSource.metaplexProgramId,
              ),
            ),
          ),
          extensions: const [
            MintExtension.known(
              MintExtensionType.metadataPointer,
              value: MintExtensionValue.metadataPointer(metadataAddress: null),
            ),
          ],
        ),
      );
      final tile = find.widgetWithText(ListTile, 'Metadata account');
      await scrollTo(tester, tile);
      expect(find.text('Metadata pointer'), findsOneWidget);
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('Token metadata'), findsNothing);
      expect(find.text('Metaplex PDA'), findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.text(pda.toBase58())),
        findsOneWidget,
      );
    },
  );

  testWidgets('shows unavailable metadata as plain text below its heading', (
    tester,
  ) async {
    var progressSubscriptions = 0;
    final progress = StreamController<ClusterProgress>.broadcast(
      onListen: () => progressSubscriptions++,
    );
    addTearDown(progress.close);
    await showMint(
      tester,
      mint.copyWith(supply: TokenAmount(BigInt.zero)),
      progress: progress.stream,
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 decimals'), findsOneWidget);
    final unavailable = find.text('Unavailable');
    await scrollTo(tester, unavailable);
    expect(find.text('Extensions'), findsNothing);
    expect(find.text('No extensions'), findsNothing);
    expect(find.text('Token metadata'), findsNothing);
    final heading = tester.getRect(find.text('Metadata'));
    final value = tester.getRect(unavailable);
    expect(value.left, heading.left);
    expect(value.top - heading.bottom, 4);
    expect(
      find.ancestor(of: unavailable, matching: find.byType(Card)),
      findsNothing,
    );
    expect(progressSubscriptions, 0);
  });
}
