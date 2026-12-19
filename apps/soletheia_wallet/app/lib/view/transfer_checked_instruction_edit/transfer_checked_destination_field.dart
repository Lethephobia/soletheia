import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/root.dart';
import '../../token/token_account_avatar.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_checked_instruction_edit_view_model.dart';

class TransferCheckedDestinationField extends ConsumerStatefulWidget {
  const TransferCheckedDestinationField({super.key, required this.index});

  final int? index;

  @override
  ConsumerState<TransferCheckedDestinationField> createState() {
    return _TransferCheckedDestinationFieldState();
  }
}

class _TransferCheckedDestinationFieldState
    extends ConsumerState<TransferCheckedDestinationField> {
  final _focus = FocusNode();
  late final _controller = TextEditingController(
    text: ref
        .read(transferCheckedInstructionEditViewModelProvider(widget.index))
        ?.destination,
  );

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = transferCheckedInstructionEditViewModelProvider(
      widget.index,
    );
    final form = ref.watch(provider);
    if (form == null) return const SizedBox.shrink();
    final model = ref.read(provider.notifier);
    final destination = form.validDestination;
    final selected = form.selected;
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: _controller,
      focusNode: _focus,
      onChanged: model.editDestination,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: l10n.transferCheckedInstructionDestination,
        prefixIcon: switch (form.checkingDestination) {
          true => const Padding(
            padding: EdgeInsets.all(12),
            child: CircularProgressIndicator(),
          ),
          false when destination != null && selected != null =>
            TransferFieldAvatar(
              child: TokenAccountAvatar(
                info: selected.info,
                owner: destination.owner,
              ),
            ),
          false => null,
        },
        helperText: l10n.transferCheckedInstructionDestinationHint,
        helperMaxLines: 2,
        errorMaxLines: 3,
        errorText:
            form.submitted && !form.checkingDestination && destination == null
            ? l10n.transferCheckedInstructionInvalidDestination
            : null,
        suffixIcon: form.destination.isNotEmpty
            ? IconButton(
                tooltip: l10n.transferInstructionClearDestination,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  model.editDestination('');
                  _focus.requestFocus();
                },
              )
            : IconButton(
                tooltip: l10n.transferCheckedInstructionScanDestination,
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () async {
                  FocusScope.of(context).unfocus();
                  final address = await const ScanRoute(addressOnly: true)
                      .push<AccountAddress>(context);
                  if (!mounted || address == null) return;
                  _controller.text = address.toBase58();
                  model.editDestination(_controller.text);
                },
              ),
      ),
    );
  }
}
