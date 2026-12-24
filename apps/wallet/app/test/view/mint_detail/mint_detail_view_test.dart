import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/mint_detail/mint_detail_group.dart';
import 'package:soletheia/view/mint_detail/mint_extension_section.dart';
import 'package:soletheia/view/token_holding_detail/mint_detail_tile.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/test_fungible_token_holding_reader.dart';
import '../../support/wallet_account_test_container.dart';

class _Holdings extends TestFungibleTokenHoldingReader {
  const _Holdings(this.mint);

  final MintAccount mint;

  @override
  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner) {
    return Stream.value([
      FungibleTokenHolding(mintAccount: mint, accounts: const []),
    ]);
  }
}

class _OffchainMetadata implements TokenOffchainMetadataReader {
  _OffchainMetadata(this.documents);

  final Map<TokenMetadataUri, TokenMetadataJson> documents;
  final requests = <TokenMetadataUri>[];

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    requests.add(uri);
    final document = documents[uri];
    if (document == null) throw const TokenOffchainMetadataReadFailed();
    return TokenOffchainMetadata(json: document);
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

  ClusterProgress progressAtSlot(int slot) {
    return ClusterProgress(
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
    );
  }

  Future<void> showMint(
    WidgetTester tester,
    MintAccount account, {
    Stream<ClusterProgress> progress = const Stream.empty(),
    TokenOffchainMetadataReader? offchainReader,
    bool settle = true,
  }) async {
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final holdings = _Holdings(account);
    final chain = TestChainAccounts(
      await holdings.holdingsFor(account.address.value).first,
    );
    final container = await walletAccountTestContainer(
      accountReader: (_) => chain,
      mintReader: chain.mintReader,
      repository: repository,
      holdingReader: (_) => holdings,
      offchainReader: offchainReader,
      clusterProgress: progress,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.byType(TokenBalanceTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MintDetailTile));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    double delta = 160,
    bool settle = true,
  }) async {
    await tester.scrollUntilVisible(
      target,
      delta,
      scrollable: find.descendant(
        of: find.byType(MintDetailView),
        matching: find.byType(Scrollable),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }

  Future<void> checkEncodedField(
    WidgetTester tester,
    String label,
    String encoded,
  ) async {
    final field = find.widgetWithText(TokenDetailField, label);
    await scrollTo(tester, field);
    final value = find.descendant(of: field, matching: find.text(encoded));
    final surface = find
        .ancestor(of: value, matching: find.byType(Material))
        .first;
    expect(
      tester.widget<Material>(surface).color,
      Theme.of(tester.element(value)).colorScheme.surfaceContainerLowest,
    );

    final copy = find.descendant(
      of: field,
      matching: find.byTooltip('Copy Base64 ($label)'),
    );
    await Scrollable.ensureVisible(tester.element(copy), alignment: 0.5);
    await tester.pumpAndSettle();
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    try {
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, encoded);
      expect(find.text('Base64 value copied.'), findsOneWidget);
      ScaffoldMessenger.of(tester.element(copy)).clearSnackBars();
      await tester.pumpAndSettle();
    } finally {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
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
      final marker = find.widgetWithText(MintDetailGroup, 'Non-transferable');
      await scrollTo(tester, marker);
      expect(tester.widget<MintDetailGroup>(marker).child, isNull);
      final transfer = find.widgetWithText(
        TokenAuthorityField,
        'Confidential transfer mint authority',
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
        await checkEncodedField(tester, label, encoded);
      }
    },
  );

  for (final authority in [AccountAddress(Uint8List(32)..last = 42), null]) {
    testWidgets(
      'displays confidential transfer fees with authority ${authority == null ? 'unset' : 'set'}',
      (tester) async {
        final key = ElGamalPubkey(Uint8List(32)..last = 3);
        final amount = ElGamalCiphertext(Uint8List(64)..last = 4);
        await showMint(
          tester,
          mint.copyWith(
            extensions: [
              MintExtension.known(
                MintExtensionType.confidentialTransferFeeConfig,
                value: MintExtensionValue.confidentialTransferFeeConfig(
                  authority: authority,
                  withdrawWithheldAuthorityElgamalPubkey: key,
                  harvestToMintEnabled: true,
                  withheldAmount: amount,
                ),
              ),
            ],
          ),
        );
        await scrollTo(tester, find.text('Harvest to mint enabled'));
        for (final (label, encoded) in [
          ('Fee withdrawal ElGamal public key', key.toBase64()),
          ('Withheld confidential transfer fees', amount.toBase64()),
        ]) {
          await checkEncodedField(tester, label, encoded);
        }
        final field = find.widgetWithText(
          TokenAuthorityField,
          'Confidential transfer fee config authority',
        );
        final tile = find.descendant(
          of: field,
          matching: find.byType(AccountListTile),
        );
        if (authority == null) {
          expect(tile, findsNothing);
          expect(
            find.descendant(of: field, matching: find.text('None')),
            findsOneWidget,
          );
        } else {
          await Scrollable.ensureVisible(tester.element(tile), alignment: 0.5);
          await tester.pumpAndSettle();
          await tester.tap(tile);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<AccountDetailView>(find.byType(AccountDetailView))
                .address,
            authority.toBase58(),
          );
        }
      },
    );
  }

  testWidgets('labels each hook and group pointer authority with its role', (
    tester,
  ) async {
    final hookAuthority = AccountAddress(Uint8List(32)..last = 2);
    final groupAuthority = AccountAddress(Uint8List(32)..last = 3);
    final memberAuthority = AccountAddress(Uint8List(32)..last = 4);
    await showMint(
      tester,
      mint.copyWith(
        extensions: [
          MintExtension.known(
            MintExtensionType.transferHook,
            value: MintExtensionValue.transferHook(
              programId: mint.program.address,
              authority: hookAuthority,
            ),
          ),
          MintExtension.known(
            MintExtensionType.groupPointer,
            value: MintExtensionValue.groupPointer(
              groupAddress: mint.address.value,
              authority: groupAuthority,
            ),
          ),
          MintExtension.known(
            MintExtensionType.groupMemberPointer,
            value: MintExtensionValue.groupMemberPointer(
              memberAddress: mint.address.value,
              authority: memberAuthority,
            ),
          ),
        ],
      ),
    );
    for (final (label, address) in [
      ('Transfer hook authority', hookAuthority),
      ('Group pointer authority', groupAuthority),
      ('Group member pointer authority', memberAuthority),
    ]) {
      final field = find.widgetWithText(TokenAuthorityField, label);
      await scrollTo(tester, field);
      final tile = find.descendant(
        of: field,
        matching: find.byType(AccountListTile),
      );
      expect(tester.widget<AccountListTile>(tile).address, address);
    }
  });

  testWidgets(
    'shows signed interest rates, timestamps, and extension authority accounts',
    (tester) async {
      final rateAuthority = AccountAddress(Uint8List(32)..last = 11);
      final groupAuthority = AccountAddress(Uint8List(32)..last = 12);
      final scaleAuthority = AccountAddress(Uint8List(32)..last = 13);
      final pauseAuthority = AccountAddress(Uint8List(32)..last = 14);
      await showMint(
        tester,
        mint.copyWith(
          extensions: [
            MintExtension.known(
              MintExtensionType.interestBearingConfig,
              value: MintExtensionValue.interestBearingConfig(
                rateAuthority: rateAuthority,
                initializationTimestamp: const UnixTimestamp(-1),
                preUpdateAverageRate: InterestRateBasisPoints(175),
                lastUpdateTimestamp: const UnixTimestamp(4102444800),
                currentRate: InterestRateBasisPoints(-25),
              ),
            ),
            MintExtension.known(
              MintExtensionType.tokenGroup,
              value: MintExtensionValue.tokenGroup(
                TokenGroup(
                  updateAuthority: groupAuthority,
                  size: TokenGroupSize(BigInt.one),
                  maxSize: TokenGroupSize(BigInt.two),
                ),
              ),
            ),
            MintExtension.known(
              MintExtensionType.scaledUiAmount,
              value: MintExtensionValue.scaledUiAmount(
                ScaledUiAmountMultiplier(1),
                ScaledUiAmountMultiplier(1),
                const UnixTimestamp(0),
                authority: scaleAuthority,
              ),
            ),
            MintExtension.known(
              MintExtensionType.pausable,
              value: MintExtensionValue.pausable(
                authority: pauseAuthority,
                paused: false,
              ),
            ),
          ],
        ),
      );
      for (final (label, value) in [
        ('Current interest rate', '-0.25% (-25 bps) per year'),
        ('Average rate before last update', '1.75% (175 bps) per year'),
        ('Interest initialized at', '1969-12-31T23:59:59.000Z (Unix time -1)'),
        (
          'Interest rate last updated at',
          '2100-01-01T00:00:00.000Z (Unix time 4,102,444,800)',
        ),
      ]) {
        final field = find.widgetWithText(TokenDetailField, label);
        await scrollTo(tester, field);
        expect(
          find.descendant(of: field, matching: findDetailText(value)),
          findsOneWidget,
        );
      }
      for (final (label, address) in [
        ('Interest rate authority', rateAuthority),
        ('Token group update authority', groupAuthority),
        ('UI amount multiplier authority', scaleAuthority),
        ('Pause authority', pauseAuthority),
      ]) {
        final field = find.widgetWithText(TokenAuthorityField, label);
        await scrollTo(tester, field);
        final tile = find.descendant(
          of: field,
          matching: find.byType(AccountListTile),
        );
        expect(tester.widget<AccountListTile>(tile).address, address);
      }
    },
  );

  testWidgets('shows raw Unix seconds for times beyond the calendar range', (
    tester,
  ) async {
    await showMint(
      tester,
      mint.copyWith(
        extensions: [
          MintExtension.known(
            MintExtensionType.interestBearingConfig,
            value: MintExtensionValue.interestBearingConfig(
              rateAuthority: null,
              initializationTimestamp: const UnixTimestamp(
                -9223372036854775807 - 1,
              ),
              preUpdateAverageRate: InterestRateBasisPoints(0),
              lastUpdateTimestamp: const UnixTimestamp(9223372036854775807),
              currentRate: InterestRateBasisPoints(0),
            ),
          ),
        ],
      ),
    );
    await scrollTo(
      tester,
      findDetailText('Unix time -9,223,372,036,854,775,808'),
    );
    await scrollTo(
      tester,
      findDetailText('Unix time 9,223,372,036,854,775,807'),
    );
    final authority = find.widgetWithText(
      TokenAuthorityField,
      'Interest rate authority',
    );
    await scrollTo(tester, authority);
    expect(
      find.descendant(of: authority, matching: find.text('None')),
      findsOneWidget,
    );
  });

  for (final available in [true, false]) {
    testWidgets(
      'shows the inline metadata URI with JSON available: $available',
      (
        tester,
      ) async {
        final inline = TokenMetadataUri.tryParse(
          'https://example.test/mint.json',
        )!;
        final external = TokenMetadataUri.tryParse(
          'https://example.test/external.json',
        )!;
        const source = TokenMetadataJson('{"nested":{"custom":1.00}}\n');
        const other = TokenMetadataJson('{"other":true}');
        final reader = _OffchainMetadata({
          if (available) inline: source,
          external: other,
        });
        await showMint(
          tester,
          mint.copyWith(
            metadata: TokenMetadata(
              name: const TokenName('External'),
              symbol: const TokenSymbol('EXT'),
              uri: external,
              source: TokenMetadataSource.metaplex(
                address: AccountAddress(Uint8List(32)..last = 2),
                owner: AccountAddress.fromBase58(
                  TokenMetadataSource.metaplexProgramId,
                ),
              ),
            ),
            extensions: [
              MintExtension.known(
                MintExtensionType.tokenMetadata,
                value: MintExtensionValue.tokenMetadata(
                  const TokenName('Inline'),
                  const TokenSymbol('IN'),
                  inline,
                ),
              ),
            ],
          ),
          offchainReader: reader,
          settle: available,
        );
        await scrollTo(
          tester,
          find.text(inline.value.toString()),
          settle: available,
        );
        final panel = find.text(source.format());
        expect(panel, available ? findsOneWidget : findsNothing);
        expect(find.text(other.format()), findsNothing);
        expect(
          find.byTooltip('Copy metadata JSON'),
          available ? findsOneWidget : findsNothing,
        );
        final requests = reader.requests.where((uri) => uri == inline);
        expect(requests, hasLength(1));
        if (!available) {
          expect(find.byType(LinearProgressIndicator), findsNothing);
          final indicator = tester.widget<CircularProgressIndicator>(
            find.byType(CircularProgressIndicator),
          );
          expect(indicator.semanticsLabel, 'Retrying token metadata download');
          reader.documents[inline] = source;
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();
          expect(requests, hasLength(2));
          expect(find.byType(CircularProgressIndicator), findsNothing);
          expect(panel, findsOneWidget);
          expect(find.byTooltip('Copy metadata JSON'), findsOneWidget);
        } else {
          final material = tester.widget<Material>(
            find.ancestor(of: panel, matching: find.byType(Material)).first,
          );
          expect(
            material.color,
            Theme.of(tester.element(panel)).colorScheme.surfaceContainerLowest,
          );
          expect(
            find.ancestor(of: panel, matching: find.byType(SelectionArea)),
            findsWidgets,
          );
        }
      },
    );
  }

  testWidgets('shows mint extensions with their on-chain settings', (
    tester,
  ) async {
    final pointerAuthority = AccountAddress(Uint8List(32)..last = 2);
    final updateAuthority = AccountAddress(Uint8List(32)..last = 3);
    final uri = TokenMetadataUri.tryParse(
      'https://example.test/metadata.json',
    )!;
    await showMint(
      tester,
      mint.copyWith(
        decimals: TokenDecimals(2),
        mintAuthority: pointerAuthority,
        metadata: TokenMetadata(
          name: const TokenName('Reed'),
          symbol: const TokenSymbol('REED'),
          updateAuthority: updateAuthority,
          uri: uri,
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
              authority: pointerAuthority,
              metadataAddress: mint.address.value,
            ),
          ),
          MintExtension.known(
            MintExtensionType.tokenMetadata,
            value: MintExtensionValue.tokenMetadata(
              const TokenName('Reed'),
              const TokenSymbol('REED'),
              uri,
              updateAuthority: updateAuthority,
              additionalMetadata: TokenAdditionalMetadata({
                'website': 'Raw on-chain value',
              }),
            ),
          ),
          transferFeeConfig,
          MintExtension.unknown(MintExtensionTypeId(300)),
        ],
      ),
      offchainReader: _OffchainMetadata({uri: const TokenMetadataJson('{}')}),
    );
    expect(find.text('Reed'), findsWidgets);
    expect(find.text('REED'), findsWidgets);
    await scrollTo(tester, find.text('Unknown extension #300'));
    final metadata = find.widgetWithText(MintExtensionSection, 'Metadata URI');
    await scrollTo(tester, metadata);
    for (final value in ['Reed', 'REED', 'Reed · REED']) {
      expect(
        find.descendant(of: metadata, matching: find.text(value)),
        findsNothing,
      );
    }
    expect(
      find.descendant(of: metadata, matching: find.text(uri.value.toString())),
      findsOneWidget,
    );
    for (final (label, address) in [
      ('Metadata pointer authority', pointerAuthority),
      ('Metadata update authority', updateAuthority),
    ]) {
      final field = find.widgetWithText(TokenAuthorityField, label);
      final tile = find.descendant(
        of: field,
        matching: find.byType(AccountListTile),
      );
      expect(tester.widget<AccountListTile>(tile).address, address);
    }
    expect(find.text('Extensions'), findsNothing);
    expect(find.text('Metadata'), findsNothing);
    expect(find.text('Metadata pointer'), findsOneWidget);
    expect(find.text('Points to this mint'), findsOneWidget);
    expect(
      find.widgetWithText(ListTile, 'Token metadata account'),
      findsNothing,
    );
    expect(find.text('Token metadata'), findsNothing);
    expect(
      find.descendant(of: metadata, matching: find.text('Metadata pointer')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: metadata, matching: find.byType(Divider)),
      findsNothing,
    );
    expect(find.text('website'), findsOneWidget);
    expect(find.text('Raw on-chain value'), findsOneWidget);
    await scrollTo(tester, find.text('Transfer fee config'));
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
        find.descendant(of: schedules, matching: findDetailText(text)),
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
        matching: findDetailText('1,234.01 REED'),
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
        matching: find.text('None'),
      ),
      findsOneWidget,
    );
    expect(find.text('Project metadata'), findsNothing);
  });

  testWidgets(
    'keeps the on-chain name when only the symbol matches the mint header',
    (tester) async {
      await showMint(
        tester,
        mint.copyWith(
          metadata: TokenMetadata(
            name: const TokenName('Display name'),
            symbol: const TokenSymbol('REED'),
            source: TokenMetadataSource.metaplex(
              address: AccountAddress(Uint8List(32)..last = 4),
              owner: AccountAddress(Uint8List(32)..last = 5),
            ),
          ),
          extensions: const [
            MintExtension.known(
              MintExtensionType.tokenMetadata,
              value: MintExtensionValue.tokenMetadata(
                TokenName('On-chain name'),
                TokenSymbol('REED'),
                null,
              ),
            ),
          ],
        ),
      );
      final metadata = find.widgetWithText(
        MintExtensionSection,
        'On-chain name',
      );
      await scrollTo(tester, metadata);
      expect(
        find.descendant(of: metadata, matching: find.text('On-chain name')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: metadata, matching: find.textContaining('REED')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'leaves no empty metadata section when the header already shows every field',
    (tester) async {
      const name = TokenName('Reed');
      const symbol = TokenSymbol('REED');
      await showMint(
        tester,
        mint.copyWith(
          metadata: TokenMetadata(
            name: name,
            symbol: symbol,
            source: TokenMetadataSource.metadataPointer(
              address: mint.address.value,
              owner: AccountAddress.fromBase58(mint.program.programId),
            ),
          ),
          extensions: const [
            MintExtension.known(
              MintExtensionType.tokenMetadata,
              value: MintExtensionValue.tokenMetadata(name, symbol, null),
            ),
          ],
        ),
      );
      await scrollTo(tester, find.text('Metadata pointer'));
      expect(find.text('Points to this mint'), findsOneWidget);
      expect(
        find.widgetWithText(ListTile, 'Token metadata account'),
        findsNothing,
      );
      expect(find.text('Token metadata'), findsNothing);
      expect(find.byType(MintExtensionSection), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MintDetailView),
          matching: find.byType(Divider),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'groups separated metadata extensions by their combined visible fields',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1000, 1600);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      const name = TokenName('Reed');
      const symbol = TokenSymbol('REED');
      final address = mint.address.value;
      await showMint(
        tester,
        mint.copyWith(
          metadata: TokenMetadata(
            name: name,
            symbol: symbol,
            source: TokenMetadataSource.metadataPointer(
              address: address,
              owner: mint.program.address,
            ),
          ),
          extensions: [
            MintExtension.known(
              MintExtensionType.tokenMetadata,
              value: MintExtensionValue.tokenMetadata(
                name,
                symbol,
                null,
                updateAuthority: address,
              ),
            ),
            const MintExtension.known(
              MintExtensionType.pausable,
              value: MintExtensionValue.pausable(paused: false),
            ),
            const MintExtension.known(MintExtensionType.nonTransferable),
            MintExtension.known(
              MintExtensionType.metadataPointer,
              value: MintExtensionValue.metadataPointer(
                metadataAddress: address,
              ),
            ),
          ],
        ),
      );
      final group = find.widgetWithText(
        MintExtensionSection,
        'Points to this mint',
      );
      expect(
        find.descendant(
          of: group,
          matching: find.text('Metadata update authority'),
        ),
        findsOneWidget,
      );
      expect(find.text('Metadata pointer'), findsOneWidget);
      final dividers = find.descendant(
        of: find.byType(MintDetailView),
        matching: find.byType(Divider),
      );
      expect(dividers, findsNWidgets(2));
      final sections = [
        find.text('Non-transferable'),
        dividers.first,
        find.text('Pausable'),
        dividers.last,
        group,
      ];
      for (var i = 1; i < sections.length; i++) {
        expect(
          tester.getBottomLeft(sections[i - 1]).dy,
          lessThanOrEqualTo(tester.getTopLeft(sections[i]).dy),
        );
      }
    },
  );

  for (final hasMultipleFields in [false, true]) {
    for (final hasProjectMetadata in [false, true]) {
      testWidgets(
        'groups mint sections by visible fields (multiple fields: $hasMultipleFields, project metadata: $hasProjectMetadata)',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(1000, 1800);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPhysicalSize);
          const name = TokenName('Reed');
          const symbol = TokenSymbol('REED');
          await showMint(
            tester,
            mint.copyWith(
              metadata: TokenMetadata(
                name: name,
                symbol: symbol,
                source: TokenMetadataSource.metaplex(
                  address: AccountAddress(Uint8List(32)..last = 4),
                  owner: AccountAddress(Uint8List(32)..last = 5),
                ),
                additionalMetadata: hasProjectMetadata
                    ? TokenAdditionalMetadata({'Network': 'Test'})
                    : const TokenAdditionalMetadata.empty(),
              ),
              extensions: [
                MintExtension.known(
                  MintExtensionType.groupPointer,
                  value: MintExtensionValue.groupPointer(
                    groupAddress: mint.address.value,
                    authority: hasMultipleFields ? mint.address.value : null,
                  ),
                ),
                const MintExtension.known(
                  MintExtensionType.tokenMetadata,
                  value: MintExtensionValue.tokenMetadata(name, symbol, null),
                ),
                if (hasMultipleFields)
                  const MintExtension.known(
                    MintExtensionType.pausable,
                    value: MintExtensionValue.pausable(paused: false),
                  ),
                MintExtension.known(
                  MintExtensionType.mintCloseAuthority,
                  value: MintExtensionValue.mintCloseAuthority(
                    mint.address.value,
                  ),
                ),
                const MintExtension.known(MintExtensionType.nonTransferable),
              ],
            ),
          );
          final dividers = find.descendant(
            of: find.byType(MintDetailView),
            matching: find.byType(Divider),
          );
          expect(
            dividers,
            findsNWidgets(
              (hasMultipleFields ? 2 : 0) + (hasProjectMetadata ? 1 : 0),
            ),
          );
          expect(find.text('Project metadata'), findsNothing);
          final program = find.byType(TokenProgramTile);
          final sections = [
            program,
            if (!hasMultipleFields) find.text('Group pointer'),
            find.text('Mint close authority'),
            find.text('Non-transferable'),
            find.text('Metaplex PDA'),
            if (hasMultipleFields) ...[
              dividers.at(0),
              find.text('Group pointer'),
              dividers.at(1),
              find.text('Pausable'),
            ],
            if (hasProjectMetadata) ...[
              dividers.last,
              find.text('Network'),
              find.text('Test'),
            ],
          ];
          for (var i = 1; i < sections.length; i++) {
            expect(
              tester.getBottomLeft(sections[i - 1]).dy,
              lessThanOrEqualTo(tester.getTopLeft(sections[i]).dy),
            );
          }
          for (var i = 0; i < dividers.evaluate().length; i++) {
            final rect = tester.getRect(dividers.at(i));
            expect(rect.left, tester.getRect(program).left);
            expect(rect.right, tester.getRect(program).right);
          }
        },
      );
    }
  }

  for (final width in [400.0, 1360.0]) {
    testWidgets(
      'keeps the scroll extent and epoch subscription at the bottom at width $width',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 730);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        var subscriptions = 0;
        final progress = StreamController<ClusterProgress>.broadcast(
          onListen: () => subscriptions++,
        );
        addTearDown(progress.close);
        await showMint(
          tester,
          mint.copyWith(
            extensions: [
              transferFeeConfig,
              MintExtension.known(
                MintExtensionType.tokenMetadata,
                value: MintExtensionValue.tokenMetadata(
                  const TokenName('Test mint'),
                  const TokenSymbol('TEST'),
                  null,
                  additionalMetadata: TokenAdditionalMetadata({
                    for (var i = 0; i <= 30; i++) 'Attribute $i': 'Value $i',
                  }),
                ),
              ),
            ],
          ),
          progress: progress.stream,
        );
        await scrollTo(tester, find.text('Transfer fee config'));
        progress.add(progressAtSlot(32));
        await tester.pumpAndSettle();
        final activeFee = findDetailText('From epoch 1 · Max 345 TEST');
        expect(activeFee, findsOneWidget);

        await scrollTo(tester, find.text('Attribute 30'));
        expect(activeFee, findsNothing);
        expect(progress.hasListener, isTrue);

        final detail = find.byType(MintDetailView);
        final scrollable = find.descendant(
          of: detail,
          matching: find.byType(Scrollable),
        );
        final position = tester.state<ScrollableState>(scrollable).position;
        final bottom = position.maxScrollExtent;
        position.jumpTo(bottom);
        await tester.pumpAndSettle();
        await tester.trackpadFling(scrollable, const Offset(0, -500), 2000);
        expect(position.pixels, greaterThan(bottom));
        for (var frame = 0; frame < 90; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          expect(position.maxScrollExtent, bottom);
        }
        expect(position.pixels, bottom);
        expect(position.isScrollingNotifier.value, isFalse);

        await scrollTo(tester, activeFee, delta: -160);
        expect(subscriptions, 1);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(progress.hasListener, isFalse);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }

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
        progress.add(progressAtSlot(slot));
        await tester.pumpAndSettle();
      }

      final newer = findDetailText('Newer · From epoch 1 · Max 3.45');
      final older = findDetailText('Older · From epoch 0 · Max 2');
      final currentOld = findDetailText('Current · From epoch 0 · Max 2');
      final activeFee = findDetailText('From epoch 1 · Max 3.45');
      final heading = find.text('Transfer fee config');
      final headingWithEpoch = find.text('Transfer fee config · Epoch 0');
      final scheduled = findDetailText('Scheduled · From epoch 1 · Max 3.45');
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
      expect(findDetailText('0.1% (10 bps)'), findsNothing);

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
      final tile = find.widgetWithText(ListTile, 'Token metadata account');
      await scrollTo(tester, tile);
      expect(find.text('Metadata pointer'), findsOneWidget);
      expect(
        find.descendant(
          of: find.widgetWithText(MintDetailGroup, 'Metadata pointer'),
          matching: find.text('None'),
        ),
        findsOneWidget,
      );
      expect(find.text('Token metadata'), findsNothing);
      expect(find.text('Metaplex PDA'), findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.text(pda.toBase58())),
        findsOneWidget,
      );
    },
  );

  testWidgets('omits the metadata section when the mint has no metadata', (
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
    expect(
      find.descendant(
        of: find.widgetWithText(TokenDetailField, 'Supply'),
        matching: find.widgetWithText(TokenAmountLabel, '0'),
      ),
      findsOneWidget,
    );
    expect(findDetailText('0 decimals'), findsOneWidget);
    await scrollTo(tester, find.text('Token program'));
    expect(find.text('Extensions'), findsNothing);
    expect(find.text('No extensions'), findsNothing);
    expect(find.text('Token metadata'), findsNothing);
    expect(find.text('Metadata'), findsNothing);
    expect(find.text('Unavailable'), findsNothing);
    expect(find.text('Project metadata'), findsNothing);
    expect(progressSubscriptions, 0);
  });
}
