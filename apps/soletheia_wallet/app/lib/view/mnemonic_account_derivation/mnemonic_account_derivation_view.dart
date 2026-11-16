import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/account_list.dart';
import '../account_list/account_list_view_model.dart';
import 'mnemonic_account_derivation_path_field.dart';
import 'mnemonic_account_derivation_passphrase_field.dart';
import 'mnemonic_account_derivation_status.dart';
import 'mnemonic_account_derivation_view_model.dart';

class MnemonicAccountDerivationView extends ConsumerWidget {
  const MnemonicAccountDerivationView({super.key, required this.mnemonicId});

  final String mnemonicId;

  static const double _maxContentWidth = 560;
  static const double _contentPadding = 24;
  static const double _fieldSpacing = 12;
  static const double _sectionSpacing = 24;
  static const double _progressHeight = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(
      mnemonicAccountDerivationViewModelProvider(mnemonicId),
    );
    final l10n = AppLocalizations.of(context);
    ref.listen(
      mnemonicAccountDerivationViewModelProvider(mnemonicId)
          .select((form) => form.status),
      (_, next) {
        final message = switch (next) {
          MnemonicAccountDerivationStatus.succeeded =>
            l10n.mnemonicAccountDerivationSuccess,
          MnemonicAccountDerivationStatus.mismatch =>
            l10n.mnemonicAccountDerivationMismatch,
          MnemonicAccountDerivationStatus.duplicate =>
            l10n.mnemonicAccountDerivationDuplicate,
          MnemonicAccountDerivationStatus.failed =>
            l10n.mnemonicAccountDerivationFailure,
          MnemonicAccountDerivationStatus.saveFailed => l10n.accountSaveFailure,
          _ => null,
        };
        if (message == null) return;
        final messengerContext =
            next == MnemonicAccountDerivationStatus.succeeded
            ? Navigator.of(context, rootNavigator: true).context
            : context;
        ScaffoldMessenger.of(messengerContext)
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        if (next == MnemonicAccountDerivationStatus.succeeded) {
          ref.invalidate(accountListViewModelProvider);
          AccountListRoute.open(context, mnemonicId: mnemonicId);
        }
      },
    );
    final surface = Theme.of(context).colorScheme.surfaceContainer;
    final isWide = Bp.of(context).isAtLeast(Bp.expanded);
    final material = MaterialLocalizations.of(context);
    final cancel = form.isFormLocked ? null : () => Navigator.of(context).pop();
    final onAdd = form.canSubmit
        ? ref
              .read(
                mnemonicAccountDerivationViewModelProvider(mnemonicId).notifier,
              )
              .derive
        : null;
    final addButton = TextButton(
      onPressed: onAdd,
      child: Text(
        form.status == MnemonicAccountDerivationStatus.saveFailed
            ? l10n.accountSaveRetryLabel
            : l10n.mnemonicAccountDerivationSubmitLabel,
      ),
    );
    final appBar = AppBar(
      backgroundColor: surface,
      automaticallyImplyLeading: false,
      leading: isWide
          ? null
          : IconButton(
              tooltip: material.closeButtonTooltip,
              icon: const Icon(Icons.close),
              onPressed: cancel,
            ),
      title: Text(l10n.mnemonicAccountDerivationTitle),
      titleSpacing: isWide ? _contentPadding : null,
      actions: isWide ? null : [addButton],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_progressHeight),
        child: SizedBox(
          width: double.infinity,
          height: _progressHeight,
          child: switch (form.status) {
            MnemonicAccountDerivationStatus.busy =>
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _sectionSpacing,
            children: [
              if (form.pendingAccount == null)
                MnemonicAccountDerivationPassphraseField(
                  mnemonicId: mnemonicId,
                ),
              MnemonicAccountDerivationPathField(mnemonicId: mnemonicId),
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
          TextButton(
            onPressed: cancel,
            child: Text(material.cancelButtonLabel),
          ),
          addButton,
        ],
      ),
    );
    return PopScope(
      canPop: !form.isFormLocked,
      child: isWide
          ? SafeArea(
              child: Dialog(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                clipBehavior: Clip.antiAlias,
                backgroundColor: surface,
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
                backgroundColor: surface,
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
