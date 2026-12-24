import 'package:application/transaction.dart';

/// Matches runtime log frames to the compiled instruction order, including CPIs.
/// Program-written "Program log:" messages never match these runtime markers.
abstract final class InstructionLogDecoder {
  static final _invoke = _runtimeLine(r'invoke \[([0-9]+)\]$');
  static final _consumed = _runtimeLine(
    r'consumed ([0-9]{1,20}) of [0-9]+ compute units$',
  );
  static final _exit = _runtimeLine(r'(?:success$|failed: )');

  static RegExp _runtimeLine(String suffix) {
    return RegExp('^Program ([1-9A-HJ-NP-Za-km-z]{32,44}) $suffix');
  }

  // Signature precompiles may execute without an invocation log frame.
  static const _precompiles = {
    'Ed25519SigVerify111111111111111111111111111',
    'KeccakSecp256k11111111111111111111111111111',
    'Secp256r1SigVerify1111111111111111111111111',
  };

  static ({
    Map<(int, int?), ComputeUnits> computeUnits,
    Map<(int, int?), InstructionLogRange> ranges,
  })
  decode(
    List<String>? messages,
    List<TransactionAccount> accounts,
    List<TransactionInstruction> instructions,
    List<TransactionInnerInstructions>? groups,
  ) {
    if (messages == null || messages.isEmpty) {
      return (computeUnits: const {}, ranges: const {});
    }
    final keys = [for (final account in accounts) account.pubkey.toBase58()];
    final inner = {
      for (final group in groups ?? const <TransactionInnerInstructions>[])
        group.index.value: group.instructions,
    };
    final stack = <({String program, (int, int?)? position, int start})>[];
    final ranges = <(int, int?), InstructionLogRange>{};
    final result = <(int, int?), ComputeUnits>{};
    var outerIndex = -1;
    var innerIndex = 0;
    var offset = 0;
    for (; offset < messages.length; offset++) {
      final line = messages[offset];
      if (line == InstructionLogRange.truncationMarker) break;
      final invoke = _invoke.firstMatch(line);
      if (invoke != null) {
        final depth = int.tryParse(invoke[2]!);
        if (depth != stack.length + 1) break;
        final program = invoke[1]!;
        (int, int?)? position;
        if (depth == 1) {
          outerIndex++;
          while (outerIndex < instructions.length) {
            final expected =
                keys[instructions[outerIndex].programIdIndex.value];
            if (expected == program || !_precompiles.contains(expected)) break;
            outerIndex++;
          }
          if (outerIndex >= instructions.length ||
              keys[instructions[outerIndex].programIdIndex.value] != program) {
            break;
          }
          innerIndex = 0;
          position = (outerIndex, null);
        } else {
          final calls = inner[outerIndex];
          if (calls != null && innerIndex < calls.length) {
            final call = calls[innerIndex];
            if (keys[call.programIdIndex.value] == program &&
                (call.stackHeight == null ||
                    call.stackHeight!.value == depth)) {
              position = (outerIndex, innerIndex++);
            } else {
              // An unmatched CPI makes later CPI indices in this group ambiguous.
              innerIndex = calls.length;
            }
          }
        }
        stack.add((program: program, position: position, start: offset));
        continue;
      }
      final consumed = _consumed.firstMatch(line);
      if (consumed != null) {
        if (stack.isEmpty || stack.last.program != consumed[1]) break;
        final value = BigInt.parse(consumed[2]!);
        if (stack.last.position case final position?
            when value.bitLength <= 64) {
          result[position] = ComputeUnits(value);
        }
        continue;
      }
      final exit = _exit.firstMatch(line);
      if (exit != null) {
        if (stack.isEmpty || stack.last.program != exit[1]) break;
        final frame = stack.removeLast();
        if (frame.position case final position?) {
          ranges[position] = InstructionLogRange(
            start: frame.start,
            end: offset + 1,
          );
        }
      }
    }
    // Keep only the prefix we could associate. A broken boundary never
    // assigns the remaining lines to this invocation or its siblings.
    for (final frame in stack) {
      if (frame.position case final position?) {
        ranges[position] = InstructionLogRange(
          start: frame.start,
          end: offset,
          truncated: true,
        );
      }
    }
    return (computeUnits: result, ranges: ranges);
  }
}
