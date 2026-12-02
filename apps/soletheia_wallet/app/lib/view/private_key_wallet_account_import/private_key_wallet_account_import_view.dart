import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing.dart';
import '../wallet_account_list/wallet_account_list_view_model.dart';
import 'private_key_wallet_account_import_status.dart';
import 'private_key_wallet_account_import_view_model.dart';

class PrivateKeyWalletAccountImportView extends ConsumerWidget {
  const PrivateKeyWalletAccountImportView({super.key});

  static const double _maxContentWidth = 560;
  static const double _contentPadding = 24;
  static const double _fieldSpacing = 12;
  static const double _progressHeight = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(privateKeyWalletAccountImportViewModelProvider);
    final l10n = AppLocalizations.of(context);
    ref.listen(
      privateKeyWalletAccountImportViewModelProvider.select(
        (form) => form.status,
      ),
      (_, next) {
        final message = switch (next) {
          PrivateKeyWalletAccountImportSucceeded() =>
            l10n.privateKeyWalletAccountImportSuccess,
          PrivateKeyWalletAccountImportFailed() =>
            l10n.privateKeyWalletAccountImportFailure,
          PrivateKeyWalletAccountImportSaveFailed() =>
            l10n.walletAccountSaveFailure,
          _ => null,
        };
        if (message == null) return;
        final messengerContext = next is PrivateKeyWalletAccountImportSucceeded
            ? Navigator.of(context, rootNavigator: true).context
            : context;
        ScaffoldMessenger.of(messengerContext)
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        if (next is PrivateKeyWalletAccountImportSucceeded) {
          ref.invalidate(walletAccountListViewModelProvider);
          WalletAccountListRoute.afterAddition(context);
        }
      },
    );
    final isWide = Bp.of(context).isAtLeast(Bp.medium);
    final material = MaterialLocalizations.of(context);
    final cancel = form.isFormLocked
        ? null
        : () => Navigator.of(context).maybePop();
    final onImport = form.canSubmit
        ? ref
              .read(privateKeyWalletAccountImportViewModelProvider.notifier)
              .importPrivateKey
        : null;
    final importButton = TextButton(
      onPressed: onImport,
      child: Text(
        form.status is PrivateKeyWalletAccountImportSaveFailed
            ? l10n.walletAccountSaveRetryLabel
            : l10n.privateKeyWalletAccountImportSubmitLabel,
      ),
    );
    final appBar = AppBar(
      backgroundColor: isWide ? Colors.transparent : null,
      automaticallyImplyLeading: false,
      leading: isWide
          ? null
          : IconButton(
              tooltip: material.closeButtonTooltip,
              icon: const Icon(Icons.close),
              onPressed: cancel,
            ),
      title: Text(l10n.privateKeyWalletAccountImportTitle),
      titleSpacing: isWide ? _contentPadding : null,
      actions: isWide ? null : [importButton],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_progressHeight),
        child: SizedBox(
          width: double.infinity,
          height: _progressHeight,
          child: switch (form.status) {
            PrivateKeyWalletAccountImporting() ||
            PrivateKeyWalletAccountImportSaving() =>
              const LinearProgressIndicator(),
            _ => null,
          },
        ),
      ),
    );
    final fields = SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(_contentPadding),
          child: form.keysImported
              ? const SizedBox.shrink()
              : TextFormField(
                  initialValue: form.privateKey,
                  enabled: !form.isFormLocked,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  spellCheckConfiguration:
                      const SpellCheckConfiguration.disabled(),
                  keyboardType: TextInputType.visiblePassword,
                  decoration: InputDecoration(
                    labelText: l10n.privateKeyWalletAccountImportKeyLabel,
                    helperText: l10n.privateKeyWalletAccountImportKeyHelper,
                    helperMaxLines: 2,
                    errorText: form.hasPrivateKeyError
                        ? l10n.privateKeyWalletAccountImportInvalidKey
                        : null,
                  ),
                  onChanged: ref
                      .read(
                        privateKeyWalletAccountImportViewModelProvider.notifier,
                      )
                      .setPrivateKey,
                ),
        ),
      ),
    );
    final actions = Padding(
      padding: const EdgeInsets.fromLTRB(
        _contentPadding,
        0,
        _contentPadding,
        _contentPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: _fieldSpacing,
        children: [
          TextButton(
            onPressed: cancel,
            child: Text(material.cancelButtonLabel),
          ),
          importButton,
        ],
      ),
    );
    return DiscardChangesScope(
      hasChanges: form.hasChanges,
      locked: form.isFormLocked,
      child: isWide
          ? SafeArea(
              child: Dialog(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: appBar.preferredSize.height,
                          child: appBar,
                        ),
                        Flexible(child: fields),
                        actions,
                      ],
                    ),
                    // The dialog has its own messenger for status SnackBars.
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: Scaffold(backgroundColor: Colors.transparent),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Dialog.fullscreen(
              child: Scaffold(
                appBar: appBar,
                body: SafeArea(
                  top: false,
                  child: Align(alignment: Alignment.topCenter, child: fields),
                ),
              ),
            ),
    );
  }
}
