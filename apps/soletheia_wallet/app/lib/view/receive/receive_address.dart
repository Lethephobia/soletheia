import 'package:bs58/bs58.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../account.dart';
import '../../l10n.dart';

class ReceiveAddress extends ConsumerWidget {
  const ReceiveAddress({super.key});

  static const _borderRadius = BorderRadius.all(Radius.circular(16));
  static const _addressPadding = EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(currentAccountAddressProvider);
    return switch (current) {
      AsyncData(value: final owner?) => Builder(
        builder: (context) {
          final address = base58.encode(owner.bytes);
          return Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: _borderRadius,
                    child: QrImageView(
                      data: address,
                      size: 240,
                      padding: const EdgeInsets.all(32),
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.circle,
                        color: Colors.black,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.circle,
                        color: Colors.black,
                      ),
                      semanticsLabel: l10n.receiveMyCode,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: _borderRadius,
                    child: Padding(
                      padding: _addressPadding,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: SelectableText(address)),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            tooltip: l10n.receiveCopy,
                            onPressed: () async {
                              String message;
                              try {
                                await Clipboard.setData(
                                  ClipboardData(text: address),
                                );
                                message = l10n.accountAddressCopied;
                              } on PlatformException {
                                message = l10n.receiveCopyError;
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(message)),
                                );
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
          );
        },
      ),
      AsyncData() => Center(child: Text(l10n.receiveNoAddress)),
      AsyncError() => Center(child: Text(l10n.receiveAddressError)),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
    };
  }
}
