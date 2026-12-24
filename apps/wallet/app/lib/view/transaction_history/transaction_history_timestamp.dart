import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TransactionHistoryTimestamp extends StatefulWidget {
  const TransactionHistoryTimestamp({
    super.key,
    required this.timestamp,
    required this.selected,
  });

  final DateTime timestamp;
  final bool selected;

  @override
  State<TransactionHistoryTimestamp> createState() {
    return _TransactionHistoryTimestampState();
  }
}

class _TransactionHistoryTimestampState
    extends State<TransactionHistoryTimestamp> {
  static const _week = Duration(days: 7);

  Timer? _timer;
  late Duration _age;

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void didUpdateWidget(TransactionHistoryTimestamp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.timestamp != widget.timestamp) _update();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _update() {
    _timer?.cancel();
    _age = clock.now().difference(widget.timestamp);
    if (_age >= _week) return;

    // Only wake this label when its displayed unit changes.
    final next = switch (_age) {
      Duration(isNegative: true) => const Duration(minutes: 1),
      Duration(inHours: 0) => Duration(minutes: _age.inMinutes + 1),
      Duration(inDays: 0) => Duration(hours: _age.inHours + 1),
      _ => Duration(days: _age.inDays + 1),
    };
    _timer = Timer(next - _age, () => setState(_update));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final label = switch (_age) {
      Duration(inMinutes: <= 0) => l10n.transactionHistoryJustNow,
      Duration(inHours: 0) => l10n.transactionHistoryMinutesAgo(_age.inMinutes),
      Duration(inDays: 0) => l10n.transactionHistoryHoursAgo(_age.inHours),
      _ when _age < _week => l10n.transactionHistoryDaysAgo(_age.inDays),
      _ => widget.timestamp.toLocal().toIso8601String().split('T').first,
    };
    return Text(
      label,
      style: theme.textTheme.labelSmall?.copyWith(
        color: widget.selected
            ? theme.colorScheme.onSecondaryContainer
            : theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
