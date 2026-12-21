import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_view_model.dart';
import 'l10n.dart';
import 'routing.dart';
import 'theme.dart';
import 'view/vanity_search.dart';

class App extends ConsumerWidget {
  const App({super.key});

  static const _delegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAccountsReady = ref.watch(appViewModelProvider);
    if (!walletAccountsReady) {
      return MaterialApp(
        onGenerateTitle: _title,
        localizationsDelegates: _delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.dark,
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) {
                return CircularProgressIndicator(
                  semanticsLabel: AppLocalizations.of(context)
                      .walletAccountsLoading,
                );
              },
            ),
          ),
        ),
      );
    }
    return MaterialApp.router(
      builder: (_, child) => VanitySearchFeedback(child: child!),
      onGenerateTitle: _title,
      localizationsDelegates: _delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.dark,
      routerConfig: ref.watch(routerProvider),
    );
  }

  static String _title(BuildContext context) =>
      AppLocalizations.of(context).appTitle;
}
