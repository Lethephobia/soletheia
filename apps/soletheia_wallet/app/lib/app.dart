import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'account.dart';
import 'l10n.dart';
import 'routing.dart';
import 'theme.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> {
  static const _delegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];
  bool _accountsReady = false;

  @override
  Widget build(BuildContext context) {
    if (!_accountsReady) {
      final accounts = ref.watch(accountsProvider);
      if (accounts is AsyncData) {
        _accountsReady = true;
      } else {
        return MaterialApp(
          onGenerateTitle: _title,
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark,
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return switch (accounts) {
                    AsyncValue(hasError: true) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.accountsLoadFailure),
                        TextButton(
                          onPressed: () => ref.invalidate(accountsProvider),
                          child: Text(l10n.accountsLoadRetry),
                        ),
                      ],
                    ),
                    _ => const CircularProgressIndicator(),
                  };
                },
              ),
            ),
          ),
        );
      }
    }
    return MaterialApp.router(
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
