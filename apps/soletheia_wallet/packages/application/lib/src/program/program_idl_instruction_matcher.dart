import 'dart:convert';
import 'dart:typed_data';

import 'package:bs58/bs58.dart';

import 'program_idl_discriminator_rule.dart';
import 'program_idl_instruction.dart';
import 'program_idl_type.dart';
import 'program_idl_value.dart';

/// Matches explicit wire discriminators only. A shared prefix is not enough
/// to identify a call when more than one definition matches.
class ProgramIdlInstructionMatcher {
  const ProgramIdlInstructionMatcher(this._data);

  final Uint8List _data;

  ProgramIdlInstruction? match(List<ProgramIdlInstruction> instructions) {
    ProgramIdlInstruction? result;
    for (final instruction in instructions) {
      final matches = switch (instruction) {
        AnchorIdlInstruction(:final discriminator) =>
          discriminator != null && _matches(0, discriminator.bytes),
        CodamaIdlInstruction(:final discriminators) =>
          discriminators.isNotEmpty &&
              discriminators.every((rule) => _matchesRule(instruction, rule)),
      };
      if (!matches) continue;
      if (result != null) return null;
      result = instruction;
    }
    if (result case CodamaIdlInstruction(:final subInstructions)
        when subInstructions.isNotEmpty) {
      return match(subInstructions) ?? result;
    }
    return result;
  }

  bool _matchesRule(
    CodamaIdlInstruction instruction,
    ProgramIdlDiscriminatorRule rule,
  ) {
    switch (rule) {
      case SizeIdlDiscriminator(:final size):
        return _data.length == size;
      case FieldIdlDiscriminator(:final name, :final offset):
        final field = instruction.arguments
            .where((f) => f.name == name)
            .firstOrNull;
        return field != null &&
            _matchesValue(offset, field.type, field.defaultValue);
      case ConstantIdlDiscriminator(:final offset, :final constant):
        return _matchesValue(offset, null, constant);
      case UnknownIdlDiscriminator():
        return false;
    }
  }

  bool _matchesValue(int offset, ProgramIdlType? type, ProgramIdlValue? value) {
    switch (value) {
      case ConstantIdlValue(:final type, :final value):
        return _matchesValue(offset, type, value);
      case NumberIdlValue(number: final int number) when type is NumberIdlType:
        final width = switch (type.format) {
          'u8' => 1,
          'u16' => 2,
          'u32' => 4,
          'u64' => 8,
          _ => 0,
        };
        if (width == 0 ||
            number < 0 ||
            number.bitLength > width * 8 ||
            (type.endian != 'le' && type.endian != 'be')) {
          return false;
        }
        return _matches(offset, [
          for (var i = 0; i < width; i++)
            (number >> (8 * (type.endian == 'le' ? i : width - 1 - i))) & 255,
        ]);
      case BytesIdlValue(:final data, :final encoding):
        try {
          return switch (encoding) {
            'base58' => _matches(offset, base58.decode(data)),
            'base64' => _matches(offset, base64.decode(data)),
            'utf8' => _matches(offset, utf8.encode(data)),
            'base16' || 'hex' when data.length.isEven => _matches(offset, [
              for (var i = 0; i < data.length; i += 2)
                int.parse(data.substring(i, i + 2), radix: 16),
            ]),
            _ => false,
          };
        } on FormatException {
          return false;
        } on ArgumentError {
          return false;
        }
      default:
        return false;
    }
  }

  bool _matches(int offset, List<int> bytes) {
    if (bytes.isEmpty || offset < 0 || offset + bytes.length > _data.length) {
      return false;
    }
    for (var i = 0; i < bytes.length; i++) {
      if (_data[offset + i] != bytes[i]) return false;
    }
    return true;
  }
}
