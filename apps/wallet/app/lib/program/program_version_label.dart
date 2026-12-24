import '../l10n.dart';

String? programVersionLabel(AppLocalizations l10n, String? version) {
  final value = version?.trim();
  if (value == null || value.isEmpty) return null;
  if (value.startsWith('v') || value.startsWith('V')) return value;
  return l10n.programIdlVersion(value);
}
