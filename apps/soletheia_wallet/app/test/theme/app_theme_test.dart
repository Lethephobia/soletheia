import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/view.dart';

import '../support/pump_wallet_widget.dart';
import '../support/wallet_account_test_container.dart';

void main() {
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
