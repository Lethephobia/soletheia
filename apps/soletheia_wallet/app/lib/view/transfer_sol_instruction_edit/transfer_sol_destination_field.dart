import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account/account_address_avatar.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../transaction/transfer_field_avatar.dart';
import 'transfer_sol_destination_error.dart';
import 'transfer_sol_destination_suggestions.dart';
import 'transfer_sol_destination_view_model.dart';

class TransferSolDestinationField extends ConsumerStatefulWidget {
  const TransferSolDestinationField({
    super.key,
    required this.source,
    required this.value,
    required this.address,
    required this.error,
    required this.onChanged,
    required this.onScan,
  });

  final AccountAddress source;
  final String value;
  final AccountAddress? address;
  final TransferSolDestinationError? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onScan;

  @override
  ConsumerState<TransferSolDestinationField> createState() {
    return _TransferSolDestinationFieldState();
  }
}

class _TransferSolDestinationFieldState
    extends ConsumerState<TransferSolDestinationField> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  final _overlay = OverlayPortalController();
  final _menu = MenuController();
  final _highlightKey = GlobalKey();
  AccountAddress? _highlighted;
  late AccountAddress _menuAddress;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(TransferSolDestinationField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) {
      _overlay.show();
    } else {
      _overlay.hide();
      if (_highlighted != null) setState(() => _highlighted = null);
    }
  }

  void _select(AccountAddress address) {
    _focus.unfocus();
    widget.onChanged(address.toBase58());
  }

  void _move(List<AccountAddress> options, int step) {
    final index = options.indexWhere((address) => address == _highlighted);
    final next = index < 0 && step < 0
        ? options.length - 1
        : (index + step) % options.length;
    setState(() => _highlighted = options[next]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _highlightKey.currentContext;
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.5);
    });
  }

  Future<void> _remove(AccountAddress address) async {
    final provider = transferSolDestinationViewModelProvider(
      widget.source,
      widget.value,
    );
    try {
      await ref.read(provider.notifier).remove(address);
    } on TransferDestinationHistoryRemoveFailed {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).transferSolDestinationRemoveError,
          ),
        ),
      );
    }
  }

  Future<void> _openMenu(AccountAddress address, Offset position) async {
    if (Bp.of(context) != Bp.compact) {
      final box = context.findRenderObject()! as RenderBox;
      _menuAddress = address;
      _menu.open(position: box.globalToLocal(position));
      return;
    }
    final remove = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(
              AppLocalizations.of(context).transferSolDestinationRemove,
            ),
            onTap: () => Navigator.pop(context, true),
          ),
        );
      },
    );
    if (mounted && remove == true) await _remove(address);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(
      transferSolDestinationViewModelProvider(widget.source, widget.value),
    );
    final options = [...state.recent, ...state.accounts];
    final field = TextFormField(
      controller: _controller,
      focusNode: _focus,
      onTap: _overlay.show,
      onTapOutside: (_) => _focus.unfocus(),
      onChanged: (value) {
        _highlighted = null;
        widget.onChanged(value);
      },
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: l10n.transferSolInstructionDestination,
        prefixIcon: switch (widget.address) {
          final address? => TransferFieldAvatar(
            child: AccountAddressAvatar(address: address),
          ),
          null => null,
        },
        suffixIcon: widget.value.isEmpty
            ? IconButton(
                tooltip: l10n.transferSolInstructionScanDestination,
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: widget.onScan,
              )
            : IconButton(
                tooltip: l10n.transferInstructionClearDestination,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _highlighted = null;
                  _controller.clear();
                  widget.onChanged('');
                  _focus.requestFocus();
                },
              ),
        helperText: l10n.transferSolInstructionRequired,
        errorMaxLines: 3,
        errorText: switch (widget.error) {
          TransferSolDestinationError.invalidAddress =>
            l10n.transferSolInstructionInvalidDestination,
          TransferSolDestinationError.sameAsSource =>
            l10n.transferSolInstructionMaxToSelf,
          null => null,
        },
      ),
    );
    return MenuAnchor(
      controller: _menu,
      consumeOutsideTap: true,
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.delete_outline),
          onPressed: () => _remove(_menuAddress),
          child: Text(l10n.transferSolDestinationRemove),
        ),
      ],
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _overlay,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: (context, info) {
          return TransferSolDestinationSuggestions(
            anchor: MatrixUtils.transformRect(
              info.childPaintTransform,
              Offset.zero & info.childSize,
            ),
            recent: state.recent,
            accounts: state.accounts,
            retrying: state.retrying,
            highlighted: _highlighted,
            highlightKey: _highlightKey,
            onSelected: _select,
            onOpenMenu: _openMenu,
            onRemove: _remove,
          );
        },
        child: CallbackShortcuts(
          bindings: {
            if (options.isNotEmpty) ...{
              const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                  _move(options, 1),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _move(options, -1),
              const SingleActivator(LogicalKeyboardKey.escape): _focus.unfocus,
              if (_highlighted case final address?
                  when options.contains(address))
                const SingleActivator(LogicalKeyboardKey.enter): () =>
                    _select(address),
            },
          },
          child: field,
        ),
      ),
    );
  }
}
