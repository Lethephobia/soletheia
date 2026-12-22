import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/theme.dart';
import 'package:soletheia/view.dart';

import '../support/pump_wallet_widget.dart';
import '../support/wallet_account_test_container.dart';

void main() {
  testWidgets('filter chips change shape and color with selection', (
    tester,
  ) async {
    final theme = AppTheme.dark;
    var selected = false;
    await pumpWalletWidget(
      tester,
      MaterialApp(
        theme: theme,
        home: Material(
          child: Center(
            child: StatefulBuilder(
              builder: (context, setState) {
                return FilterChip(
                  label: const Text('Filter'),
                  selected: selected,
                  onSelected: (value) => setState(() => selected = value),
                );
              },
            ),
          ),
        ),
      ),
    );
    final chip = find.byType(FilterChip);
    final ink = find.descendant(of: chip, matching: find.byType(Ink));
    final normal = tester.widget<Ink>(ink).decoration! as ShapeDecoration;
    final border = normal.shape as RoundedRectangleBorder;
    expect(border.borderRadius, BorderRadius.circular(12));
    expect(border.side, BorderSide(color: theme.colorScheme.outlineVariant));
    expect(tester.getSize(ink).height, 32);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    final active = tester.widget<Ink>(ink).decoration! as ShapeDecoration;
    expect(active.shape, isA<StadiumBorder>());
    expect(tester.getSize(ink).height, 32);
    expect(active.color, theme.colorScheme.secondaryContainer);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(tester.widget<Ink>(ink).decoration, normal);
  });

  testWidgets('stays dark regardless of system brightness', (tester) async {
    final allowRuntimeFetching = GoogleFonts.config.allowRuntimeFetching;
    GoogleFonts.config.allowRuntimeFetching = false;
    addTearDown(() {
      GoogleFonts.config.allowRuntimeFetching = allowRuntimeFetching;
    });
    final dispatcher = tester.binding.platformDispatcher;
    addTearDown(dispatcher.clearPlatformBrightnessTestValue);
    dispatcher.platformBrightnessTestValue = Brightness.light;

    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(
        container: await walletAccountTestContainer(),
        child: const App(),
      ),
    );

    final theme = Theme.of(tester.element(find.byType(OnboardingView)));
    expect(theme.textTheme.bodyMedium?.fontFamily, startsWith('NotoSansJP'));
    expect(
      theme.primaryTextTheme.bodyMedium?.fontFamily,
      startsWith('NotoSansJP'),
    );

    Brightness brightness() {
      return Theme.of(tester.element(find.byType(OnboardingView))).brightness;
    }

    expect(brightness(), Brightness.dark);

    dispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);

    dispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });
}
