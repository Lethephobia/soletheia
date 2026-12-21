import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing.dart';
import '../wallet_account_list/wallet_account_list_view_model.dart';
import 'mnemonic_creation_method_field.dart';
import 'mnemonic_passphrase_field.dart';
import 'mnemonic_vanity_search_progress.dart';
import 'mnemonic_wallet_account_creation_status.dart';
import 'mnemonic_wallet_account_creation_view_model.dart';
import 'mnemonic_word_count_field.dart';
import 'mnemonic_wordlist_field.dart';
import 'wallet_account_derivation_path_field.dart';

class MnemonicWalletAccountCreationView extends ConsumerWidget {
  const MnemonicWalletAccountCreationView({super.key});

  static const double _contentPadding = 24;
  static const double _fieldSpacing = 12;
  static const double _sectionSpacing = 24;
  static const double _progressHeight = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(mnemonicWalletAccountCreationViewModelProvider);
    final l10n = AppLocalizations.of(context);
    ref.listen(
      mnemonicWalletAccountCreationViewModelProvider.select(
        (form) => form.status,
      ),
      (_, next) {
        final message = switch (next) {
          MnemonicWalletAccountCreationSucceeded() =>
            l10n.mnemonicWalletAccountCreationSuccess,
          MnemonicWalletAccountCreationFailed() =>
            l10n.mnemonicWalletAccountCreationFailure,
          _ => null,
        };
        if (message == null) return;
        final messengerContext = next is MnemonicWalletAccountCreationSucceeded
            ? Navigator.of(context, rootNavigator: true).context
            : context;
        ScaffoldMessenger.of(messengerContext)
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        if (next is MnemonicWalletAccountCreationSucceeded) {
          ref.invalidate(walletAccountListViewModelProvider);
          WalletAccountListRoute.afterAddition(
            context,
            mnemonicId: base58.encode(next.mnemonicId.bytes),
          );
        }
      },
    );
    final isWide = Bp.of(context).isAtLeast(Bp.medium);
    final material = MaterialLocalizations.of(context);
    final cancel = form.isFormLocked
        ? null
        : () => Navigator.of(context).maybePop();
    final onCreate = form.canSubmit
        ? ref
              .read(mnemonicWalletAccountCreationViewModelProvider.notifier)
              .createWalletAccount
        : null;
    final progress = switch (form.status) {
      MnemonicWalletAccountSearching(:final progress) =>
        MnemonicVanitySearchProgress(progress: progress),
      _ => null,
    };
    final backgroundButton =
        progress != null &&
            !OnboardingRoute.contains(GoRouterState.of(context).uri)
        ? TextButton(
            onPressed: () {
              final model = ref.read(
                mnemonicWalletAccountCreationViewModelProvider.notifier,
              );
              if (model.runInBackground()) Navigator.of(context).pop();
            },
            child: Text(l10n.mnemonicWalletAccountCreationRunInBackground),
          )
        : null;
    final createButton = TextButton(
      onPressed: progress != null
          ? ref
                .read(mnemonicWalletAccountCreationViewModelProvider.notifier)
                .cancelVanitySearch
          : onCreate,
      child: Text(
        progress != null
            ? l10n.mnemonicWalletAccountCreationCancelSearch
            : l10n.mnemonicWalletAccountCreationSubmitLabel,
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
      title: Text(l10n.mnemonicWalletAccountCreationTitle),
      titleSpacing: isWide ? _contentPadding : null,
      actions: isWide ? null : [createButton],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_progressHeight),
        child: SizedBox(
          width: double.infinity,
          height: _progressHeight,
          child: switch (form.status) {
            MnemonicWalletAccountSearching() ||
            MnemonicWalletAccountCreating() ||
            MnemonicWalletAccountSaving() => LinearProgressIndicator(
              semanticsLabel: l10n.mnemonicWalletAccountCreating,
            ),
            _ => null,
          },
        ),
      ),
    );
    final fields = SingleChildScrollView(
      child: SizedBox(
        width: DialogTheme.of(context).constraints?.maxWidth,
        child: const Padding(
          padding: EdgeInsets.all(_contentPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _sectionSpacing,
            children: [
              MnemonicWordlistField(),
              MnemonicWordCountField(),
              MnemonicCreationMethodField(),
              MnemonicPassphraseField(),
              WalletAccountDerivationPathField(),
            ],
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
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: _fieldSpacing,
        children: [
          if (progress != null)
            progress
          else
            TextButton(
              onPressed: cancel,
              child: Text(material.cancelButtonLabel),
            ),
          createButton,
          ?backgroundButton,
        ],
      ),
    );
    return DiscardChangesScope(
      hasChanges: form.hasChanges,
      locked: form.isFormLocked,
      child: isWide
          ? SafeArea(
              child: Dialog(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (progress != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            _contentPadding,
                            _fieldSpacing,
                            _contentPadding,
                            0,
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [progress, ?backgroundButton],
                          ),
                        ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: fields,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
