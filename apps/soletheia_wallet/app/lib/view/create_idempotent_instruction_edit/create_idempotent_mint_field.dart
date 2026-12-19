import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../routing/root.dart';
import '../../transaction/instruction_mint.dart';
import '../../transaction/instruction_suggestions.dart';
import 'create_idempotent_mint_tile.dart';

class CreateIdempotentMintField extends StatefulWidget {
  const CreateIdempotentMintField({
    super.key,
    required this.value,
    required this.label,
    required this.helper,
    required this.error,
    required this.prefixIcon,
    required this.scanTooltip,
    required this.clearTooltip,
    required this.onChanged,
    required this.suggestions,
  });

  final String value;
  final String label;
  final String helper;
  final String? error;
  final Widget? prefixIcon;
  final String scanTooltip;
  final String clearTooltip;
  final ValueChanged<String> onChanged;
  final List<InstructionMint> suggestions;

  @override
  State<CreateIdempotentMintField> createState() =>
      _CreateIdempotentMintFieldState();
}

class _CreateIdempotentMintFieldState extends State<CreateIdempotentMintField> {
  late final _controller = TextEditingController(text: widget.value);
  final _focus = FocusNode();
  final _overlay = OverlayPortalController();
  final _highlightKey = GlobalKey();
  MintAccountAddress? _highlighted;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) {
      _overlay.show();
    } else {
      _overlay.hide();
      _highlighted = null;
    }
  }

  void _select(MintAccountAddress address) {
    _focus.unfocus();
    _controller.text = address.value.toBase58();
    widget.onChanged(_controller.text);
  }

  void _move(List<InstructionMint> options, int step) {
    final index = options.indexWhere(
      (item) => item.mint.address == _highlighted,
    );
    final next = index < 0 && step < 0
        ? options.length - 1
        : (index + step) % options.length;
    setState(() => _highlighted = options[next].mint.address);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _highlightKey.currentContext;
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.5);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final options = widget.suggestions;
    final field = TextFormField(
      controller: _controller,
      focusNode: _focus,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      onTap: _overlay.show,
      onTapOutside: (_) => _focus.unfocus(),
      onChanged: (value) {
        _highlighted = null;
        widget.onChanged(value);
      },
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        errorText: widget.error,
        errorMaxLines: 3,
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.value.isEmpty
            ? IconButton(
                tooltip: widget.scanTooltip,
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () async {
                  _focus.unfocus();
                  final address = await const ScanRoute(addressOnly: true)
                      .push<AccountAddress>(context);
                  if (!mounted || address == null) return;
                  _controller.text = address.toBase58();
                  widget.onChanged(_controller.text);
                },
              )
            : IconButton(
                tooltip: widget.clearTooltip,
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _highlighted = null;
                  _controller.clear();
                  widget.onChanged('');
                  _focus.requestFocus();
                },
              ),
      ),
    );
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: _overlay,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: (context, info) {
        if (options.isEmpty) return const SizedBox.shrink();
        return InstructionSuggestions(
          anchor: MatrixUtils.transformRect(
            info.childPaintTransform,
            Offset.zero & info.childSize,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final item in options)
                CreateIdempotentMintTile(
                  key: item.mint.address == _highlighted
                      ? _highlightKey
                      : ValueKey(item.mint.address),
                  item: item,
                  highlighted: item.mint.address == _highlighted,
                  onSelected: _select,
                ),
            ],
          ),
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
                when options.any((item) => item.mint.address == address))
              const SingleActivator(LogicalKeyboardKey.enter): () =>
                  _select(address),
          },
        },
        child: field,
      ),
    );
  }
}
