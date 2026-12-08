import 'package:application/account.dart';

/// Checked access to a node in an untrusted IDL document.
class PmpIdlNode {
  const PmpIdlNode(this.raw) : _depth = 0;

  PmpIdlNode._(this.raw, this._depth) {
    if (_depth > _maxDepth) throw const FormatException('IDL nesting too deep');
  }

  static const _maxDepth = 96;
  final Object? raw;
  final int _depth;

  T asValue<T>() {
    final value = raw;
    if (value is T) return value;
    throw FormatException('Expected $T in IDL');
  }

  PmpIdlNode operator [](String key) {
    return PmpIdlNode._(asValue<Map<String, dynamic>>()[key], _depth + 1);
  }

  T? optional<T>(String key) => this[key].asValue<T?>();

  T? decode<T>(String key, T Function(PmpIdlNode) read) {
    final child = this[key];
    return child.raw == null ? null : read(child);
  }

  List<T> list<T>(String key, T Function(PmpIdlNode) read) {
    return decode(key, (node) => node.items.map(read).toList()) ?? const [];
  }

  Iterable<PmpIdlNode> get items {
    return asValue<List<dynamic>>().map(
      (value) => PmpIdlNode._(value, _depth + 1),
    );
  }

  String get name {
    final name =
        optional<String>('name') ?? this['identifier'].asValue<String>();
    if (name.isEmpty) throw const FormatException('Missing IDL name');
    return name;
  }

  String get kind => this['kind'].asValue<String>();

  List<String> get docs => list('docs', (item) => item.asValue<String>());

  int get unsigned {
    final value = asValue<int>();
    if (value < 0) throw const FormatException('Invalid unsigned IDL value');
    return value;
  }

  List<int> get bytes {
    return [
      for (final item in items)
        if (item.unsigned <= 255)
          item.unsigned
        else
          throw const FormatException('Invalid IDL byte'),
    ];
  }

  AccountAddress get address {
    final value = asValue<String>();
    if (value.length < 32 || value.length > 44) {
      throw const FormatException('Invalid IDL address length');
    }
    try {
      return AccountAddress.fromBase58(value);
    } on AccountAddressException {
      throw const FormatException('Invalid IDL address');
    } on ArgumentError {
      throw const FormatException('Invalid IDL address');
    }
  }
}
