import 'package:application/token.dart';
import 'package:infrastructure/rust.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'associated_token_account_address_deriver.g.dart';

@riverpod
AssociatedTokenAccountAddressDeriver associatedTokenAccountAddressDeriver(
  Ref ref,
) {
  return const RustAssociatedTokenAccountAddressDeriver();
}
