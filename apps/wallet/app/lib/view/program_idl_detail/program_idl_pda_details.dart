import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class ProgramIdlPdaDetails extends StatelessWidget {
  const ProgramIdlPdaDetails({
    super.key,
    required this.definition,
    this.name,
    this.seeds = const {},
    this.programId,
  }) : assert(definition != null || name != null);

  static const _gap = 8.0;
  static final _nonPrintable = RegExp(
    r'[\x00-\x1f\x7f-\x9f\u202a-\u202e\u2066-\u2069]',
  );

  final ProgramIdlPda? definition;
  final String? name;
  final Map<String, ProgramIdlValue> seeds;
  final ProgramIdlValue? programId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['monospace'],
    );
    final program = switch ((programId, definition?.program)) {
      (final value?, _) => _value(value),
      (_, ConstantIdlSeed(:final value))
          when value.length == AccountAddress.byteLength =>
        AccountAddress(Uint8List.fromList(value)).toBase58(),
      (_, final seed?) => _seed(seed),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (definition case final pda?) ...[
          TokenFieldLabel(l10n.programIdlPdaSeeds),
          DetailValueText('[${pda.seeds.map(_seed).join(', ')}]', style: style),
        ] else
          DetailValueText(_reference(), style: style),
        if (program != null) ...[
          const SizedBox(height: _gap),
          TokenFieldLabel(l10n.programIdlPdaProgram),
          DetailValueText(program, style: style),
        ],
      ],
    );
  }

  // A link alone gives us named bindings, not their derivation order.
  String _reference() {
    if (seeds.isEmpty) return name!;
    final bindings = seeds.entries.map(
      (entry) => '${entry.key} = ${_value(entry.value)}',
    );
    return '$name(${bindings.join(', ')})';
  }

  String _seed(ProgramIdlSeed seed) {
    return switch (seed) {
      ConstantIdlSeed(:final value) => _bytes(value),
      ArgumentIdlSeed(:final path) => 'args.$path',
      AccountIdlSeed(:final path) => 'accounts.$path',
      LegacyConstantIdlSeed(:final value) ||
      ValueIdlSeed(:final value) => _value(value),
      VariableIdlSeed(:final name) => switch (seeds[name]) {
        final value? => _value(value),
        null => name,
      },
    };
  }

  String _bytes(List<int> bytes) {
    final text = utf8.decode(bytes, allowMalformed: true);
    if (!_nonPrintable.hasMatch(text) &&
        !text.contains('\uFFFD') &&
        utf8.encode(text).length == bytes.length) {
      return jsonEncode(text);
    }
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
    return '0x${hex.join()}';
  }

  String _value(ProgramIdlValue value) {
    return switch (value) {
      StringIdlValue(:final string) => jsonEncode(string),
      NumberIdlValue(:final number) => number.toString(),
      BooleanIdlValue(:final boolean) => boolean.toString(),
      PublicKeyIdlValue(:final publicKey) => publicKey.toBase58(),
      BytesIdlValue(:final data, :final encoding) =>
        '$encoding(${jsonEncode(data)})',
      ConstantIdlValue(:final value) => _value(value),
      AccountIdlValue(:final name) => 'accounts.$name',
      AccountFieldIdlValue(:final account, :final path) => [
        'accounts',
        account,
        ?path,
      ].join('.'),
      ArgumentIdlValue(:final name) => 'args.$name',
      ProgramIdIdlValue() => 'programId',
      PdaIdlValue(:final name) => name,
      IdentityIdlValue() => 'identity',
      PayerIdlValue() => 'payer',
      InjectedIdlValue(:final key) => key,
      NoneIdlValue() => 'None',
      ArrayIdlValue(:final items) => '[${items.map(_value).join(', ')}]',
      UnknownIdlValue(:final kind) => kind,
    };
  }
}
