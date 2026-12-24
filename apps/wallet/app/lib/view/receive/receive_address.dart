import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'receive_qr_code.dart';
import 'receive_view_model.dart';

class ReceiveAddress extends ConsumerWidget {
  const ReceiveAddress({super.key, required this.tokenAccount});

  final String? tokenAccount;

  static const _borderRadius = BorderRadius.all(Radius.circular(16));
  static const _addressPadding = EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final provider = receiveViewModelProvider(tokenAccount);
    final current = ref.watch(provider);
    final isToken = tokenAccount != null;
    return switch (current) {
      AsyncData(value: (:final address, :final token)) => Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isToken) ...[
                Text(
                  l10n.receiveTokenAccountAddress,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              ReceiveQrCode(
                address: address,
                token: token,
                semanticsLabel: isToken
                    ? l10n.receiveTokenAccountCode
                    : l10n.receiveMyCode,
              ),
              const SizedBox(height: 16),
              Material(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: _borderRadius,
                child: Padding(
                  padding: _addressPadding,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: SelectableText(address)),
                      IconButton(
                        icon: const Icon(Icons.copy),
                        tooltip: isToken
                            ? l10n.tokenAccountDetailCopyAddress
                            : l10n.receiveCopy,
                        onPressed: () async {
                          String message;
                          try {
                            await ref
                                .read(provider.notifier)
                                .copyAddress(address);
                            message = isToken
                                ? l10n.tokenAccountDetailAddressCopied
                                : l10n.accountAddressCopied;
                          } on PlatformException {
                            message = l10n.receiveCopyError;
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(SnackBar(content: Text(message)));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      AsyncData() => Center(
        child: Text(
          isToken ? l10n.receiveTokenAccountUnavailable : l10n.receiveNoAddress,
        ),
      ),
      AsyncError() || AsyncLoading() => Center(
        child: CircularProgressIndicator(
          semanticsLabel: l10n.receiveAddressLoading,
        ),
      ),
    };
  }
}
