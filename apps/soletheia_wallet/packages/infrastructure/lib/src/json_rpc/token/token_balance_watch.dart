import 'dart:async';

import 'package:application/token.dart';

import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'balance_slot_subscription.dart';
import 'json_rpc_token_balance_reader_config.dart';
import 'token_balance_rpc.dart';

class TokenBalanceWatch {
  TokenBalanceWatch(this.client, this.webSocketClient, this.owner, this.config);

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final String owner;
  final JsonRpcTokenBalanceReaderConfig config;
  late final _rpc = TokenBalanceRpc(client, owner);
  bool _needSol = false;
  bool _needTokens = false;
  int _solSlot = 0;
  int _tokenSlot = 0;
  Lamports? _lamports;
  List<MintBalance>? _tokens;

  Stream<TokenBalances> get stream {
    const sol = 'sol';
    final events = webSocketClient.subscribe({
      sol: BalanceSlotSubscription.account(
        owner,
        commitment: TokenBalanceRpc.commitment,
      ),
      for (final program in const [
        TokenBalanceRpc.tokenProgramId,
        TokenBalanceRpc.token2022ProgramId,
      ])
        program: BalanceSlotSubscription.program(
          owner,
          programId: program,
          commitment: TokenBalanceRpc.commitment,
        ),
    });
    return JsonRpcWatch<TokenBalances>(refreshInterval: config.refreshInterval)
        .watch(
          events: events,
          onNotification: (key, slot) {
            if (key == sol) {
              if (slot > _solSlot) _solSlot = slot;
              _needSol = true;
            } else {
              if (slot > _tokenSlot) _tokenSlot = slot;
              _needTokens = true;
            }
          },
          read: _read,
        );
  }

  Future<TokenBalances> _read({required bool refreshAll}) async {
    final readSol = refreshAll || _needSol || _lamports == null;
    final readTokens = refreshAll || _needTokens || _tokens == null;
    _needSol = _needTokens = false;
    try {
      final (sol, tokens) = await (
        readSol ? _rpc.readLamports(_solSlot) : Future.value(_lamports!),
        readTokens ? _rpc.readTokens(_tokenSlot) : Future.value(_tokens!),
      ).wait;
      _lamports = sol;
      _tokens = tokens;
      return TokenBalances(lamports: sol, tokens: tokens);
    } on ParallelWaitError {
      _needSol |= readSol;
      _needTokens |= readTokens;
      throw const TokenBalanceReadFailed();
    }
  }
}
