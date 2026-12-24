import 'dart:convert';
import 'dart:typed_data';

import 'package:bs58/bs58.dart';

import '../account/account_address.dart';
import '../program/program_idl_count.dart';
import '../program/program_idl_discriminator_rule.dart';
import '../program/program_idl_field.dart';
import '../program/program_idl_instruction.dart';
import '../program/program_idl_type.dart';
import '../program/program_idl_type_def.dart';
import 'decoded_instruction_argument.dart';
import 'decoded_instruction_value.dart';

/// Reads a matched instruction. Never present a partially decoded payload.
class InstructionArgumentDecoder {
  InstructionArgumentDecoder(this._bytes, List<ProgramIdlTypeDef> types)
    : _end = _bytes.length,
      _types = {for (final type in types) type.name: type};

  // IDLs can contain cycles, zero-sized elements and untrusted counts.
  static const _maxDepth = 32;
  static const _maxValues = 4096;
  static const _u8 = ProgramIdlType.primitive('u8');
  static const _u32 = ProgramIdlType.primitive('u32');
  static const _invalid = FormatException('Invalid instruction layout');

  final Uint8List _bytes;
  final Map<String, ProgramIdlTypeDef> _types;
  int _offset = 0;
  int _end;
  int _values = 0;
  late final bool _anchor;

  List<DecodedInstructionArgument>? decode(ProgramIdlInstruction instruction) {
    _anchor = instruction is AnchorIdlInstruction;
    try {
      final List<ProgramIdlField> fields;
      final hidden = <String>{};
      switch (instruction) {
        case AnchorIdlInstruction(:final discriminator, :final args):
          if (discriminator == null) return null;
          _take(discriminator.bytes.length);
          fields = args;
        case CodamaIdlInstruction(:final arguments, :final discriminators):
          fields = arguments;
          for (final rule
              in discriminators.whereType<FieldIdlDiscriminator>()) {
            hidden.add(rule.name);
          }
      }
      final values = _fields(fields, 0);
      if (_offset != _end) return null;
      return [
        for (final field in fields)
          if (!hidden.contains(field.name))
            DecodedInstructionArgument(
              name: field.name,
              docs: field.docs,
              type: field.type,
              value: values[field.name]!,
            ),
      ];
    } on FormatException {
      return null;
    }
  }

  Uint8List _take(int size) {
    if (size < 0 || size > _end - _offset) throw _invalid;
    final start = _offset;
    _offset += size;
    return Uint8List.sublistView(_bytes, start, _offset);
  }

  Map<String, DecodedInstructionValue> _fields(
    List<ProgramIdlField> fields,
    int depth,
  ) {
    final result = <String, DecodedInstructionValue>{};
    for (final field in fields) {
      if (result.containsKey(field.name)) throw _invalid;
      result[field.name] = _read(field.type, depth + 1);
    }
    return result;
  }

  int _length(ProgramIdlType type, int depth) {
    final value = _read(type, depth + 1);
    if (value is! IntegerInstructionValue ||
        value.value.isNegative ||
        !value.value.isValidInt) {
      throw _invalid;
    }
    return value.value.toInt();
  }

  DecodedInstructionValue _read(ProgramIdlType type, int depth) {
    if (depth > _maxDepth || ++_values > _maxValues) throw _invalid;
    switch (type) {
      case PrimitiveIdlType(:final name):
        switch (name) {
          case 'pubkey' || 'publicKey':
            return DecodedInstructionValue.publicKey(
              AccountAddress(_take(AccountAddress.byteLength)),
            );
          case 'bool':
            return DecodedInstructionValue.boolean(_bool(_length(_u8, depth)));
          case 'string':
            return DecodedInstructionValue.string(
              utf8.decode(_take(_length(_u32, depth))),
            );
          case 'bytes':
            final size = _anchor ? _length(_u32, depth) : _end - _offset;
            return _items(_u8, ProgramIdlCount.fixed(size), depth);
          default:
            return _number(name, 'le');
        }
      case NumberIdlType(:final format, :final endian):
        return _number(format, endian);
      case BooleanIdlType(:final size):
        return DecodedInstructionValue.boolean(_bool(_length(size, depth)));
      case StringIdlType(:final encoding):
        final bytes = _take(_end - _offset);
        return DecodedInstructionValue.string(switch (encoding) {
          'utf8' => utf8.decode(bytes),
          'base58' => base58.encode(bytes),
          'base64' => base64.encode(bytes),
          'base16' ||
          'hex' => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(),
          _ => throw _invalid,
        });
      case DefinedIdlType(:final name, :final generics):
        final target = _types[name];
        if (target == null ||
            generics.isNotEmpty ||
            target.generics.isNotEmpty ||
            (target.serialization != null && target.serialization != 'borsh')) {
          throw _invalid;
        }
        return _read(target.type, depth + 1);
      case StructIdlType(:final fields):
        return DecodedInstructionValue.structure(_fields(fields, depth));
      case TupleIdlType(:final items):
        return DecodedInstructionValue.array([
          for (final item in items) _read(item, depth + 1),
        ]);
      case EnumIdlType(:final variants, :final size):
        final tag = _length(size ?? _u8, depth);
        for (final (index, variant) in variants.indexed) {
          if ((variant.discriminator ?? index) != tag) continue;
          final payload = variant.type;
          if (payload == null) {
            return DecodedInstructionValue.string(variant.name);
          }
          return DecodedInstructionValue.structure({
            variant.name: _read(payload, depth + 1),
          });
        }
        throw _invalid;
      case OptionIdlType(:final item, :final prefix, :final fixed):
        if (_bool(_length(prefix ?? _u8, depth))) return _read(item, depth + 1);
        if (fixed) _skipEmpty(item);
        return const DecodedInstructionValue.none();
      case RemainderOptionIdlType(:final item):
        return _offset == _end
            ? const DecodedInstructionValue.none()
            : _read(item, depth + 1);
      case VecIdlType(:final item):
        return _items(item, const ProgramIdlCount.prefixed(_u32), depth);
      case ArrayIdlType(:final item, :final count) ||
          SetIdlType(:final item, :final count):
        return _items(item, count, depth);
      case MapIdlType(:final key, :final value, :final count):
        return _items(ProgramIdlType.tuple([key, value]), count, depth);
      case FixedSizeIdlType(:final type, :final size):
        return _sized(type, size, depth);
      case SizePrefixIdlType(:final type, :final prefix):
        return _sized(type, _length(prefix, depth), depth);
      case AliasIdlType(alias: final inner) ||
          AmountIdlType(number: final inner) ||
          SolAmountIdlType(number: final inner) ||
          DateTimeIdlType(number: final inner):
        return _read(inner, depth + 1);
      default:
        throw _invalid;
    }
  }

  void _skipEmpty(ProgramIdlType item) {
    final size = switch (item) {
      PrimitiveIdlType(name: 'pubkey' || 'publicKey') =>
        AccountAddress.byteLength,
      FixedSizeIdlType(:final size) => size,
      NumberIdlType(:final format) => _width(format),
      _ => throw _invalid,
    };
    _take(size);
  }

  DecodedInstructionValue _sized(ProgramIdlType type, int size, int depth) {
    if (size < 0 || size > _end - _offset) throw _invalid;
    final end = _end;
    _end = _offset + size;
    final value = _read(type, depth + 1);
    if (_offset != _end) throw _invalid;
    _end = end;
    return value;
  }

  DecodedInstructionValue _items(
    ProgramIdlType item,
    ProgramIdlCount count,
    int depth,
  ) {
    final length = switch (count) {
      FixedIdlCount(:final value) => value,
      PrefixedIdlCount(:final prefix) => _length(prefix, depth),
      RemainderIdlCount() => null,
      GenericIdlCount() => throw _invalid,
    };
    if (length != null && (length < 0 || length > _maxValues - _values)) {
      throw _invalid;
    }
    final values = <DecodedInstructionValue>[];
    while (length == null ? _offset < _end : values.length < length) {
      final start = _offset;
      values.add(_read(item, depth + 1));
      if (length == null && _offset == start) throw _invalid;
    }
    return DecodedInstructionValue.array(values);
  }

  bool _bool(int flag) {
    return switch (flag) {
      0 => false,
      1 => true,
      _ => throw _invalid,
    };
  }

  int _width(String format) {
    return switch (format) {
      'u8' || 'i8' => 1,
      'u16' || 'i16' => 2,
      'u32' || 'i32' || 'f32' => 4,
      'u64' || 'i64' || 'f64' => 8,
      'u128' || 'i128' => 16,
      'u256' || 'i256' => 32,
      _ => throw _invalid,
    };
  }

  DecodedInstructionValue _number(String format, String order) {
    final endian = switch (order) {
      'le' => Endian.little,
      'be' => Endian.big,
      _ => throw _invalid,
    };
    final bytes = _take(_width(format));
    if (format.startsWith('f')) {
      final data = ByteData.sublistView(bytes);
      final value = format == 'f32'
          ? data.getFloat32(0, endian)
          : data.getFloat64(0, endian);
      if (!value.isFinite) throw _invalid;
      return DecodedInstructionValue.floatingPoint(value);
    }
    var number = BigInt.zero;
    for (final byte in endian == Endian.little ? bytes.reversed : bytes) {
      number = (number << 8) | BigInt.from(byte);
    }
    if (format.startsWith('i')) number = number.toSigned(bytes.length * 8);
    return DecodedInstructionValue.integer(number);
  }
}
