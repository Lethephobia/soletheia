import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/retry_backoff.dart';
import '../../transaction/transfer_checked_destination_resolver.dart';
import 'transaction_creation_view_model.dart';

part 'transfer_checked_review_view_model.g.dart';

@riverpod
class TransferCheckedReviewViewModel extends _$TransferCheckedReviewViewModel {
  @override
  AsyncValue<InstructionIndex?>? build() {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft != null &&
        draft.instructions
            .whereType<TransferCheckedInstructionDraft>()
            .isNotEmpty) {
      ref.watch(transferCheckedDestinationResolverProvider);
    }
    return null;
  }

  Future<void> review() async {
    final scope = ref;
    final draft = scope
        .read(transactionCreationViewModelProvider)
        .requireValue!;
    final resolver = scope.read(transferCheckedDestinationResolverProvider);
    state = const AsyncLoading();
    var attempt = 0;
    while (scope.mounted) {
      try {
        final invalid = await resolver.firstInvalid(draft);
        if (scope.mounted) state = AsyncData(invalid);
        return;
      } on TransferCheckedDestinationReadFailed {
        if (!await RetryBackoff.wait(scope, attempt++)) return;
      } on TransferCheckedDestinationDerivationFailed catch (error, stack) {
        if (scope.mounted) state = AsyncError(error, stack);
        return;
      }
    }
  }
}
