import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing.dart';
import '../account_list/account_list_view_model.dart';
import 'account_derivation_path_field.dart';
import 'mnemonic_account_creation_status.dart';
import 'mnemonic_account_creation_view_model.dart';
import 'mnemonic_creation_method_field.dart';
import 'mnemonic_passphrase_field.dart';
import 'mnemonic_vanity_search_progress.dart';
import 'mnemonic_word_count_field.dart';
import 'mnemonic_wordlist_field.dart';

class MnemonicAccountCreationView extends ConsumerWidget {
  const MnemonicAccountCreationView({super.key});

  static const double _maxContentWidth = 560;
  static const double _contentPadding = 24;
  static const double _fieldSpacing = 12;
  static const double _sectionSpacing = 24;
  static const double _progressHeight = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(mnemonicAccountCreationViewModelProvider);
    final l10n = AppLocalizations.of(context);
    ref.listen(
      mnemonicAccountCreationViewModelProvider.select((form) => form.status),
      (_, next) {
        final message = switch (next) {
          MnemonicAccountCreationSucceeded() =>
            l10n.mnemonicAccountCreationSuccess,
          MnemonicAccountCreationFailed() =>
            l10n.mnemonicAccountCreationFailure,
          MnemonicAccountSaveFailed() => l10n.accountSaveFailure,
          _ => null,
        };
        if (message == null) return;
        final messengerContext = next is MnemonicAccountCreationSucceeded
            ? Navigator.of(context, rootNavigator: true).context
            : context;
        ScaffoldMessenger.of(messengerContext)
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        if (next is MnemonicAccountCreationSucceeded) {
          ref.invalidate(accountListViewModelProvider);
          AccountListRoute.afterAddition(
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
              .read(mnemonicAccountCreationViewModelProvider.notifier)
              .createAccount
        : null;
    final progress = switch (form.status) {
      MnemonicAccountSearching(:final progress) => MnemonicVanitySearchProgress(
        progress: progress,
      ),
      _ => null,
    };
    final createButton = TextButton(
      onPressed: progress != null
          ? ref
                .read(mnemonicAccountCreationViewModelProvider.notifier)
                .cancelVanitySearch
          : onCreate,
      child: Text(
        progress != null
            ? l10n.mnemonicAccountCreationCancelSearch
            : form.status is MnemonicAccountSaveFailed
            ? l10n.accountSaveRetryLabel
            : l10n.mnemonicAccountCreationSubmitLabel,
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
      title: Text(l10n.mnemonicAccountCreationTitle),
      titleSpacing: isWide ? _contentPadding : null,
      actions: isWide ? null : [createButton],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_progressHeight),
        child: SizedBox(
          width: double.infinity,
          height: _progressHeight,
          child: switch (form.status) {
            MnemonicAccountSearching() ||
            MnemonicAccountCreating() ||
            MnemonicAccountSaving() => const LinearProgressIndicator(),
            _ => null,
          },
        ),
      ),
    );
    final fields = SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxContentWidth),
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
              AccountDerivationPathField(),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: _fieldSpacing,
        children: [
          if (progress != null)
            Flexible(child: progress)
          else
            TextButton(
              onPressed: cancel,
              child: Text(material.cancelButtonLabel),
            ),
          createButton,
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
                          child: progress,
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
