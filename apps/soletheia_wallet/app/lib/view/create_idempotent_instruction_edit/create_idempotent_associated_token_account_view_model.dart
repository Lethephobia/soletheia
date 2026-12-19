import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/no_retry.dart';
import '../../token/associated_token_account_address_deriver.dart';

part 'create_idempotent_associated_token_account_view_model.g.dart';

@Riverpod(retry: noRetry)
Future<TokenAccountAddress> createIdempotentAssociatedTokenAccountViewModel(
  Ref ref, {
  required AccountAddress wallet,
  required MintAccountAddress mint,
  required TokenProgram tokenProgram,
}) {
  return ref
      .watch(associatedTokenAccountAddressDeriverProvider)
      .derive(
        wallet: wallet,
        mint: mint,
        tokenProgram: tokenProgram,
      );
}
