import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../form.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../routing/wallet_account_list.dart';
import '../wallet_account_list/wallet_account_list_view_model.dart';
import 'mnemonic_wallet_account_derivation_passphrase_field.dart';
import 'mnemonic_wallet_account_derivation_path_field.dart';
import 'mnemonic_wallet_account_derivation_status.dart';
import 'mnemonic_wallet_account_derivation_view_model.dart';

class MnemonicWalletAccountDerivationView extends ConsumerWidget {
  const MnemonicWalletAccountDerivationView({
    super.key,
    required this.mnemonicId,
  });

  final String mnemonicId;

  static const double _maxContentWidth = 560;
  static const double _contentPadding = 24;
  static const double _fieldSpacing = 12;
  static const double _sectionSpacing = 24;
  static const double _progressHeight = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(
      mnemonicWalletAccountDerivationViewModelProvider(mnemonicId),
    );
    final l10n = AppLocalizations.of(context);
    ref.listen(
      mnemonicWalletAccountDerivationViewModelProvider(mnemonicId)
          .select((form) => form.status),
      (_, next) {
        final message = switch (next) {
          MnemonicWalletAccountDerivationStatus.succeeded =>
            l10n.mnemonicWalletAccountDerivationSuccess,
          MnemonicWalletAccountDerivationStatus.mismatch =>
            l10n.mnemonicWalletAccountDerivationMismatch,
          MnemonicWalletAccountDerivationStatus.duplicate =>
            l10n.mnemonicWalletAccountDerivationDuplicate,
          MnemonicWalletAccountDerivationStatus.failed =>
            l10n.mnemonicWalletAccountDerivationFailure,
          MnemonicWalletAccountDerivationStatus.saveFailed =>
            l10n.walletAccountSaveFailure,
          _ => null,
        };
        if (message == null) return;
        final messengerContext =
            next == MnemonicWalletAccountDerivationStatus.succeeded
            ? Navigator.of(context, rootNavigator: true).context
            : context;
        ScaffoldMessenger.of(messengerContext)
          ..removeCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        if (next == MnemonicWalletAccountDerivationStatus.succeeded) {
          ref.invalidate(walletAccountListViewModelProvider);
          WalletAccountListRoute.open(context, mnemonicId: mnemonicId);
        }
      },
    );
    final isWide = Bp.of(context).isAtLeast(Bp.medium);
    final material = MaterialLocalizations.of(context);
    final cancel = form.isFormLocked
        ? null
        : () => Navigator.of(context).maybePop();
    final onAdd = form.canSubmit
        ? ref
              .read(
                mnemonicWalletAccountDerivationViewModelProvider(mnemonicId)
                    .notifier,
              )
              .derive
        : null;
    final addButton = TextButton(
      onPressed: onAdd,
      child: Text(
        form.status == MnemonicWalletAccountDerivationStatus.saveFailed
            ? l10n.walletAccountSaveRetryLabel
            : l10n.mnemonicWalletAccountDerivationSubmitLabel,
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
      title: Text(l10n.mnemonicWalletAccountDerivationTitle),
      titleSpacing: isWide ? _contentPadding : null,
      actions: isWide ? null : [addButton],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(_progressHeight),
        child: SizedBox(
          width: double.infinity,
          height: _progressHeight,
          child: switch (form.status) {
            MnemonicWalletAccountDerivationStatus.busy =>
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
              if (form.pendingWalletAccount == null)
                MnemonicWalletAccountDerivationPassphraseField(
                  mnemonicId: mnemonicId,
                ),
              MnemonicWalletAccountDerivationPathField(mnemonicId: mnemonicId),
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
