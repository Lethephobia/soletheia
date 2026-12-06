import 'package:freezed_annotation/freezed_annotation.dart';

import 'program_idl_count.dart';
import 'program_idl_enum_variant.dart';
import 'program_idl_field.dart';
import 'program_idl_generic_arg.dart';
import 'program_idl_value.dart';

part 'program_idl_type.freezed.dart';

/// Recursive wire types. Named references stay symbolic, including recursive definitions.
@Freezed(copyWith: false)
sealed class ProgramIdlType with _$ProgramIdlType {
  const factory ProgramIdlType.primitive(String name) = PrimitiveIdlType;

  const factory ProgramIdlType.defined({
    required String name,
    @Default([]) List<ProgramIdlGenericArg> generics,
  }) = DefinedIdlType;

  const factory ProgramIdlType.generic(String name) = GenericIdlType;

  const factory ProgramIdlType.option({
    required ProgramIdlType item,
    ProgramIdlType? prefix,
    @Default(false) bool fixed,
  }) = OptionIdlType;

  const factory ProgramIdlType.cOption(ProgramIdlType item) = COptionIdlType;

  const factory ProgramIdlType.zeroableOption({
    required ProgramIdlType item,
    ProgramIdlValue? zeroValue,
  }) = ZeroableOptionIdlType;

  const factory ProgramIdlType.remainderOption(ProgramIdlType item) =
      RemainderOptionIdlType;

  const factory ProgramIdlType.vec(ProgramIdlType item) = VecIdlType;

  const factory ProgramIdlType.array({
    required ProgramIdlType item,
    required ProgramIdlCount count,
  }) = ArrayIdlType;

  const factory ProgramIdlType.struct(List<ProgramIdlField> fields) =
      StructIdlType;

  const factory ProgramIdlType.tuple(List<ProgramIdlType> items) = TupleIdlType;

  const factory ProgramIdlType.enumeration({
    required List<ProgramIdlEnumVariant> variants,
    ProgramIdlType? size,
  }) = EnumIdlType;

  const factory ProgramIdlType.alias(ProgramIdlType alias) = AliasIdlType;

  const factory ProgramIdlType.number({
    required String format,
    required String endian,
  }) = NumberIdlType;

  const factory ProgramIdlType.boolean(ProgramIdlType size) = BooleanIdlType;

  const factory ProgramIdlType.string(String encoding) = StringIdlType;

  const factory ProgramIdlType.map({
    required ProgramIdlType key,
    required ProgramIdlType value,
    required ProgramIdlCount count,
  }) = MapIdlType;

  const factory ProgramIdlType.set({
    required ProgramIdlType item,
    required ProgramIdlCount count,
  }) = SetIdlType;

  const factory ProgramIdlType.fixedSize({
    required ProgramIdlType type,
    required int size,
  }) = FixedSizeIdlType;

  const factory ProgramIdlType.sizePrefix({
    required ProgramIdlType type,
    required ProgramIdlType prefix,
  }) = SizePrefixIdlType;

  const factory ProgramIdlType.hiddenPrefix({
    required ProgramIdlType type,
    required List<ProgramIdlValue> prefix,
  }) = HiddenPrefixIdlType;

  const factory ProgramIdlType.hiddenSuffix({
    required ProgramIdlType type,
    required List<ProgramIdlValue> suffix,
  }) = HiddenSuffixIdlType;

  const factory ProgramIdlType.preOffset({
    required ProgramIdlType type,
    required int offset,
    required String strategy,
  }) = PreOffsetIdlType;

  const factory ProgramIdlType.postOffset({
    required ProgramIdlType type,
    required int offset,
    required String strategy,
  }) = PostOffsetIdlType;

  const factory ProgramIdlType.amount({
    required ProgramIdlType number,
    required int decimals,
    String? unit,
  }) = AmountIdlType;

  const factory ProgramIdlType.solAmount(ProgramIdlType number) =
      SolAmountIdlType;

  const factory ProgramIdlType.dateTime(ProgramIdlType number) =
      DateTimeIdlType;

  const factory ProgramIdlType.sentinel({
    required ProgramIdlType type,
    required ProgramIdlValue sentinel,
  }) = SentinelIdlType;

  const factory ProgramIdlType.unknown(String kind) = UnknownIdlType;
}
