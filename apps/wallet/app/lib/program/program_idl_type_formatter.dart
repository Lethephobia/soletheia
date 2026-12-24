import 'package:application/program.dart';

abstract final class ProgramIdlTypeFormatter {
  static String format(ProgramIdlType type) {
    return parts(type).map((part) => part.$1).join();
  }

  // Keep references distinct from primitive names and punctuation, including
  // inside nested generics. Never expand a possibly recursive named type.
  static Iterable<(String, bool)> parts(ProgramIdlType type) sync* {
    switch (type) {
      case DefinedIdlType(:final name, :final generics):
        yield (name, true);
        if (generics.isNotEmpty) {
          yield ('<', false);
          for (final (i, arg) in generics.indexed) {
            if (i > 0) yield (', ', false);
            switch (arg) {
              case TypeIdlGenericArg(:final type):
                yield* parts(type);
              case ConstIdlGenericArg(:final value):
                yield (value, false);
            }
          }
          yield ('>', false);
        }
      case PrimitiveIdlType(:final name) || GenericIdlType(:final name):
        yield (name, false);
      case UnknownIdlType(:final kind):
        yield (kind, false);
      case NumberIdlType(:final format):
        yield (format, false);
      case BooleanIdlType():
        yield ('bool', false);
      case StringIdlType():
        yield ('string', false);
      case AliasIdlType(:final alias):
        yield* parts(alias);
      case ArrayIdlType(:final item, :final count):
        yield ('[', false);
        yield* parts(item);
        switch (count) {
          case FixedIdlCount(:final value):
            yield ('; $value', false);
          case GenericIdlCount(:final name):
            yield ('; $name', false);
          case PrefixedIdlCount() || RemainderIdlCount():
            break;
        }
        yield (']', false);
      case StructIdlType(:final fields):
        yield ('{ ', false);
        for (final (i, field) in fields.indexed) {
          if (i > 0) yield (', ', false);
          yield ('${field.name}: ', false);
          yield* parts(field.type);
        }
        yield (' }', false);
      case EnumIdlType(:final variants):
        yield (variants.map((variant) => variant.name).join(' | '), false);
      case TupleIdlType(:final items):
        yield ('(', false);
        for (final (i, item) in items.indexed) {
          if (i > 0) yield (', ', false);
          yield* parts(item);
        }
        yield (')', false);
      case MapIdlType(:final key, :final value):
        yield ('Map<', false);
        yield* parts(key);
        yield (', ', false);
        yield* parts(value);
        yield ('>', false);
      case OptionIdlType(:final item):
        yield* _wrapped('Option', item);
      case COptionIdlType(:final item):
        yield* _wrapped('COption', item);
      case RemainderOptionIdlType(:final item):
        yield* _wrapped('RemainderOption', item);
      case ZeroableOptionIdlType(:final item):
        yield* _wrapped('ZeroableOption', item);
      case VecIdlType(:final item):
        yield* _wrapped('Vec', item);
      case SetIdlType(:final item):
        yield* _wrapped('Set', item);
      case AmountIdlType(:final number):
        yield* _wrapped('Amount', number);
      case SolAmountIdlType(:final number):
        yield* _wrapped('SolAmount', number);
      case DateTimeIdlType(:final number):
        yield* _wrapped('DateTime', number);
      case FixedSizeIdlType(:final type) ||
          SizePrefixIdlType(:final type) ||
          HiddenPrefixIdlType(:final type) ||
          HiddenSuffixIdlType(:final type) ||
          PreOffsetIdlType(:final type) ||
          PostOffsetIdlType(:final type) ||
          SentinelIdlType(:final type):
        yield* parts(type);
    }
  }

  static Iterable<(String, bool)> _wrapped(
    String name,
    ProgramIdlType item,
  ) sync* {
    yield ('$name<', false);
    yield* parts(item);
    yield ('>', false);
  }
}
