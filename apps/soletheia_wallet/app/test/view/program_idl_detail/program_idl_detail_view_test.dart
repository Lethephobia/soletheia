import 'dart:async';

import 'package:application/application.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        CircleAvatar,
        ColoredBox,
        Icons,
        LinearProgressIndicator,
        SelectionContainer,
        Size,
        Theme,
        Tooltip;
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/program.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/program_idl_detail/program_idl_json_view_model.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/test_chain_accounts.dart';
import '../../support/wallet_account_test_container.dart';

class _Idls implements ProgramIdlReader {
  final updates = StreamController<ProgramIdl?>.broadcast();
  final requests = <AccountAddress>[];

  @override
  Stream<ProgramIdl?> watch(AccountAddress program) {
    requests.add(program);
    return updates.stream;
  }
}

void main() {
  final address = TokenProgram.token2022.address;
  final id = address.toBase58();
  final parent = AccountAddress(Uint8List(32)..last = 21);
  final account = AccountAddress(Uint8List(32)..last = 22);
  final authority = AccountAddress(Uint8List(32)..last = 23);
  final location = '/tokens/account/${parent.toBase58()},$id';
  final document = ProgramIdl(
    address: account,
    authority: authority,
    source: ProgramIdlSource.canonicalPmp,
    instructions: const [ProgramIdlInstruction.anchor(name: 'initializeMint')],
    accounts: const [ProgramIdlAccount.anchor(name: 'Mint')],
    types: const [
      ProgramIdlTypeDef(name: 'MintType', type: ProgramIdlType.struct([])),
    ],
    events: const [ProgramIdlEvent.anchor(name: 'MintCreated')],
    errors: const [
      ProgramIdlErrorCode(name: 'BadMint', code: 6000, msg: 'Bad mint'),
    ],
    json: const ProgramIdlJson(
      '{"instructions":[{"name":"initializeMint"}],"limit":18446744073709551615}',
    ),
  );
  late _Idls reader;

  Future<ProviderContainer> start(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    reader = _Idls();
    addTearDown(reader.updates.close);
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: parent),
    );
    final chain = TestChainAccounts([]);
    chain.accounts[address] = Account.program(
      ProgramAccount.deployed(
        address: address,
        owner: AccountAddress(Uint8List(32)..last = 24),
        lamports: Lamports(BigInt.one),
        data: AccountData(Uint8List(0)),
      ),
    );
    final container = await walletAccountTestContainer(
      repository: repository,
      accountReader: (_) => chain,
      programIdlReader: (_) => reader,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final info = container.listen(programDisplayInfoProvider(id), (_, _) {});
    await tester.pumpAndSettle();
    expect(reader.requests, isEmpty);
    info.close();
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
    expect(reader.requests, [address]);
    reader.updates.add(null);
    await tester.pumpAndSettle();
    expect(find.text('IDL'), findsNothing);
    reader.updates.add(document);
    await tester.pumpAndSettle();
    final tile = find.widgetWithText(TokenDetailTile, 'Canonical PMP');
    final heading = find.widgetWithText(TokenFieldLabel, 'IDL');
    expect(heading, findsOneWidget);
    expect(tile, findsOneWidget);
    final avatar = find.descendant(
      of: tile,
      matching: find.widgetWithIcon(CircleAvatar, Icons.data_object),
    );
    expect(tester.getSize(avatar), const Size.square(36));
    final colors = Theme.of(tester.element(tile)).colorScheme;
    final circle = tester.widget<CircleAvatar>(avatar);
    expect(circle.backgroundColor, colors.surfaceContainerLowest);
    expect(circle.foregroundColor, colors.onSurfaceVariant);
    expect(
      tester.getBottomLeft(find.text('IDL')).dy,
      lessThan(tester.getTopLeft(tile).dy),
    );
    expect(
      find.descendant(of: tile, matching: find.text(account.toBase58())),
      findsOneWidget,
    );
    expect(find.widgetWithText(Tooltip, account.toBase58()), findsNothing);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    return container;
  }

  for (final width in [390.0, 1280.0]) {
    testWidgets(
      'opens the current program IDL and returns to the linked account at $width',
      (tester) async {
        final container = await start(tester, width);
        final router = container.read(routerProvider);
        expect(router.state.uri.path, endsWith('/idl'));
        expect(find.byType(ProgramIdlDetailView), findsOneWidget);
        expect(find.text('IDL account address'), findsOneWidget);
        expect(find.byTooltip('Copy IDL account address'), findsOneWidget);
        expect(find.text('IDL authority address'), findsOneWidget);
        expect(find.byTooltip('Copy IDL authority address'), findsOneWidget);
        expect(find.text(account.toBase58()), findsOneWidget);
        expect(find.text(authority.toBase58()), findsOneWidget);
        expect(
          SelectionContainer.maybeOf(
            tester.element(find.text(account.toBase58())),
          ),
          isNotNull,
        );
        expect(
          SelectionContainer.maybeOf(
            tester.element(find.text('Canonical PMP')),
          ),
          isNull,
        );
        expect(reader.requests, [address]);
        for (final (heading, name) in [
          ('Instructions', 'initializeMint'),
          ('Accounts', 'Mint'),
          ('Types', 'MintType'),
          ('Events', 'MintCreated'),
          ('Errors', 'Bad mint'),
        ]) {
          final title = find.text(heading);
          await tester.ensureVisible(title);
          await tester.tap(title);
          await tester.pumpAndSettle();
          expect(find.text(name), findsOneWidget);
          expect(
            SelectionContainer.maybeOf(tester.element(find.text(name))),
            isNull,
          );
          if (heading == 'Errors') {
            expect(find.text('BadMint'), findsOneWidget);
            expect(find.text('6000'), findsOneWidget);
          }
          await tester.tap(title);
          await tester.pumpAndSettle();
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.byType(ProgramDetailView), findsOneWidget);
        expect(find.text('IDL'), findsOneWidget);
        expect(reader.requests, [address]);
        reader.updates.add(null);
        await tester.pumpAndSettle();
        expect(find.text('IDL'), findsNothing);
        router.go('/tokens');
        await tester.pumpAndSettle();
        expect(reader.updates.hasListener, isFalse);
      },
    );
  }

  testWidgets(
    'copies the original document and formats large integers without rounding',
    (tester) async {
      final container = await start(tester, 390);
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final copy = find.byTooltip('Copy IDL JSON');
      await tester.ensureVisible(copy);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, document.json.value);
      expect(find.text('IDL JSON copied.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('IDL JSON'));
      await tester.pump();
      // Let the real formatting isolate and the widget test's fake clock advance.
      final formatted = programIdlJsonViewModelProvider(document.json);
      for (var i = 0; i < 100 && container.read(formatted).isLoading; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      expect(container.read(formatted).hasValue, isTrue);
      await tester.pumpAndSettle();
      final jsonLine = find.textContaining('18446744073709551615');
      final background = find
          .ancestor(of: jsonLine, matching: find.byType(ColoredBox))
          .first;
      expect(
        tester.widget<ColoredBox>(background).color,
        Theme.of(tester.element(jsonLine)).colorScheme.surfaceContainerLowest,
      );
      expect(SelectionContainer.maybeOf(tester.element(jsonLine)), isNotNull);
      expect(
        SelectionContainer.maybeOf(tester.element(find.text('IDL JSON'))),
        isNull,
      );
    },
  );

  testWidgets(
    'drops the old publication when the endpoint or cluster changes',
    (tester) async {
      final container = await start(tester, 390);
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(
            Cluster.mainnet,
            Cluster.devnet.defaultEndpoint,
          );
      await tester.pump();
      await tester.pump();
      expect(find.text('Canonical PMP'), findsNothing);
      reader.updates.addError(ProgramIdlReadFailed(Exception()));
      await tester.pump();
      await tester.pump();
      expect(find.text('Canonical PMP'), findsNothing);
      reader.updates.add(document);
      await tester.pumpAndSettle();
      expect(find.text('Canonical PMP'), findsOneWidget);

      // A different cluster can use the same URL.
      final requests = reader.requests.length;
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pump();
      await tester.pump();
      expect(reader.requests.length, greaterThan(requests));
      expect(find.text('Canonical PMP'), findsNothing);
      reader.updates.add(null);
      await tester.pumpAndSettle();
      expect(find.text('No IDL available.'), findsOneWidget);
    },
  );

  testWidgets(
    'an error keeps the IDL visible and recovery can replace or remove it',
    (tester) async {
      await start(tester, 390);
      reader.updates.addError(ProgramIdlReadFailed(Exception()));
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Canonical PMP'), findsOneWidget);
      reader.updates.add(
        document.copyWith(source: ProgramIdlSource.legacyAnchor),
      );
      await tester.pumpAndSettle();
      expect(find.text('Legacy Anchor'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      reader.updates.add(null);
      await tester.pumpAndSettle();
      expect(find.text('No IDL available.'), findsOneWidget);
      expect(find.text('IDL JSON'), findsNothing);
    },
  );
}
