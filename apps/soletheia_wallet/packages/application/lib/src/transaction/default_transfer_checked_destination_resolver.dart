import '../account/account.dart';
import '../account/account_address.dart';
import '../account/account_reader.dart';
import '../account/account_reader_exception.dart';
import '../account/data_account.dart';
import '../token/associated_token_account_address_deriver.dart';
import '../token/associated_token_account_address_deriver_exception.dart';
import '../token/mint_account_address.dart';
import '../token/token_account_address.dart';
import '../token/token_program.dart';
import 'instruction_draft.dart';
import 'instruction_index.dart';
import 'transaction_draft.dart';
import 'transfer_checked_destination.dart';
import 'transfer_checked_destination_resolver.dart';
import 'transfer_checked_destination_resolver_exception.dart';

final class DefaultTransferCheckedDestinationResolver
    implements TransferCheckedDestinationResolver {
  const DefaultTransferCheckedDestinationResolver({
    required this.accountReader,
    required this.associatedTokenAccountAddressDeriver,
  });

  final AccountReader accountReader;
  final AssociatedTokenAccountAddressDeriver
  associatedTokenAccountAddressDeriver;

  @override
  Future<Map<TokenAccountAddress, CreateIdempotentInstructionDraft>> planned(
    Iterable<InstructionDraft> instructions,
  ) async {
    final entries = await _derive(instructions);
    return Map.unmodifiable({
      for (final entry in entries.entries) entry.value: entry.key,
    });
  }

  Future<Map<CreateIdempotentInstructionDraft, TokenAccountAddress>> _derive(
    Iterable<InstructionDraft> instructions,
  ) async {
    final entries = instructions.whereType<CreateIdempotentInstructionDraft>();
    try {
      final derived = await Future.wait(
        entries.toSet().map((item) async {
          final address = await associatedTokenAccountAddressDeriver.derive(
            wallet: item.wallet,
            mint: item.mint,
            tokenProgram: item.tokenProgram,
          );
          return MapEntry(item, address);
        }),
      );
      return Map.fromEntries(derived);
    } on AssociatedTokenAccountAddressDeriverException catch (error) {
      throw TransferCheckedDestinationDerivationFailed(error);
    }
  }

  @override
  Stream<TransferCheckedDestination?> watch({
    required AccountAddress input,
    required bool asOwner,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
    required TokenAccountAddress source,
    required Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned,
  }) async* {
    try {
      if (!asOwner) {
        final address = TokenAccountAddress(input);
        await for (final account in accountReader.watchByAddress(input)) {
          if (account is SystemAccountVariant &&
              account.data.space == 0 &&
              account.address == input &&
              address != source &&
              !planned.containsKey(address)) {
            asOwner = true;
            break;
          }
          if (account == null &&
              !planned.containsKey(address) &&
              address != source) {
            yield TransferCheckedDestination.unconfirmedOwner(input);
          } else {
            yield _resolve(
              address: address,
              account: account,
              source: source,
              mint: mint,
              tokenProgram: tokenProgram,
              creation: planned[address],
            );
          }
        }
        if (!asOwner) return;
      }
      final address = await associatedTokenAccountAddressDeriver.derive(
        wallet: input,
        mint: mint,
        tokenProgram: tokenProgram,
      );
      await for (final account in accountReader.watchByAddress(address.value)) {
        yield _resolve(
          address: address,
          account: account,
          source: source,
          mint: mint,
          tokenProgram: tokenProgram,
          creation: planned[address],
          owner: input,
        );
      }
    } on AssociatedTokenAccountAddressDeriverException catch (error) {
      throw TransferCheckedDestinationDerivationFailed(error);
    } on AccountReaderException catch (error) {
      throw TransferCheckedDestinationReadFailed(error);
    }
  }

  ResolvedTransferCheckedDestination? _resolve({
    required TokenAccountAddress address,
    required Account? account,
    required TokenAccountAddress source,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
    required CreateIdempotentInstructionDraft? creation,
    AccountAddress? owner,
  }) {
    if (address == source) return null;
    if (creation != null &&
        (creation.mint != mint ||
            creation.tokenProgram != tokenProgram ||
            (owner != null && creation.wallet != owner))) {
      return null;
    }
    final expectedOwner = owner ?? creation?.wallet;
    if (account case DataAccountVariant(
      value: TokenAccountVariant(:final value),
    )) {
      if (value.address != address ||
          value.mint != mint ||
          value.program != tokenProgram ||
          value.frozen ||
          (expectedOwner != null && value.owner != expectedOwner)) {
        return null;
      }
      return ResolvedTransferCheckedDestination(
        address: address,
        owner: value.owner,
        fromOwner: owner != null,
        requiresCreation: false,
      );
    }
    if (account != null || expectedOwner == null) return null;
    return ResolvedTransferCheckedDestination(
      address: address,
      owner: expectedOwner,
      fromOwner: owner != null,
      requiresCreation: creation == null,
    );
  }

  @override
  Future<InstructionIndex?> firstInvalid(TransactionDraft draft) async {
    final transfers = draft.instructions
        .whereType<TransferCheckedInstructionDraft>();
    final addresses = {for (final item in transfers) item.destination.value};
    if (addresses.isEmpty) return null;
    final byInstruction = await _derive(draft.instructions);
    final preceding = <TokenAccountAddress, CreateIdempotentInstructionDraft>{};
    try {
      final accounts = await accountReader.watchMany(addresses).first;
      for (final (index, item) in draft.instructions.indexed) {
        if (item is CreateIdempotentInstructionDraft) {
          preceding[byInstruction[item]!] = item;
        } else if (item is TransferCheckedInstructionDraft) {
          final address = item.destination;
          if (!accounts.containsKey(address.value) ||
              _resolve(
                    address: address,
                    account: accounts[address.value],
                    source: item.source,
                    mint: item.mint,
                    tokenProgram: item.tokenProgram,
                    creation: preceding[address],
                  ) ==
                  null) {
            return InstructionIndex(index);
          }
        }
      }
      return null;
    } on AccountReaderException catch (error) {
      throw TransferCheckedDestinationReadFailed(error);
    }
  }
}
