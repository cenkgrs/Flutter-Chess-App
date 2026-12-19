import '../backend/analytics.dart';
import '../backend/rating_prompt.dart';
import 'dart:async';
import '../widgets/assistant_strip.dart';
import '../widgets/premove_indicator.dart';
import '../backend/feature_limits.dart';
import '../widgets/daily_limit.dart';
import '../theme/board_theme.dart';
import '../l10n/app_language.dart';
import '../share/match_share.dart';
import '../widgets/promotion_picker.dart';
import '../widgets/rok_style.dart';
import 'dart:math' as math;

import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'engine.dart';
import 'stockfish_engine.dart';
import 'engine_strength.dart';
import '../screens/profile_screen.dart';
import '../widgets/board_annotations.dart';
import '../widgets/board_surface.dart';
import '../widgets/first_use_tip.dart';
import '../widgets/move_animation.dart';
import 'premove.dart';
import '../audio/game_sounds.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen(
      {super.key,
      this.assistantMode = false,
      this.limits,
      this.initialFen,
      this.initialElo = 1500,
      this.evaluate});
  final Future<EngineEvaluation> Function(String fen, EngineStrength strength)?
      evaluate;
  final bool assistantMode;

  /// Injected by tests in place of the Supabase allowance calls.
  final DailyFeatureLimits? limits;
  final String? initialFen;
  /// [elo] is the strength the caller already asked for; without it the
  /// question is asked here.
  static Future<void> launch(BuildContext context,
      {String? fen, int? elo}) async {
    final strength = elo ?? await _chooseStrength(context);
    if (!context.mounted || strength == null) return;
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) =>
                PlayScreen(initialFen: fen, initialElo: strength)));
  }

  /// Asks which opponent to face. The engine's own range is 1320-3190; the
  /// names are what the number means to a player, since an engine setting is
  /// not an online rating and reads as one if left bare.
  static Future<int?> _chooseStrength(BuildContext context) =>
      showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (sheet) => const _StrengthSheet(),
      );

  static Future<void> launchAssistant(BuildContext context,
      {DailyFeatureLimits? limits}) async {
    if (!await checkDailyFeature(context, DailyFeature.assistantGame,
        limits: limits)) {
      return;
    }
    if (!context.mounted) return;
    // The assistant game is a game like any other: the player picks who they
    // are facing, rather than being given a fixed opponent.
    final elo = await _chooseStrength(context);
    if (!context.mounted || elo == null) return;
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => PlayScreen(
                assistantMode: true, limits: limits, initialElo: elo)));
  }

  final int initialElo;
  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  c.Chess game = c.Chess();
  int engineElo = 1500;
  String? startingFen;
  c.Color human = c.Color.WHITE;
  bool thinking = false, flipped = false, resigned = false;
  int generation = 0;
  String? selected, error, dragFrom;
  Offset? dragPosition;
  List<c.Move> targets = [];
  List<String> notation = [];
  c.Move? last;
  ChessAdvice? assistantAdvice;

  /// Whether this game has already spent a daily assistant use.
  bool assistantClaimed = false;
  bool _assistantBusy = false;

  /// The balloon opens with the board and the player may fold it away; it
  /// comes back open on the next game.
  bool assistantOpen = true;

  /// Set when the allowance ran out mid-game, so the strip stops asking.
  String? assistantNotice;
  bool resultShown = false;
  Premove? premove;
  final drawing = BoardDrawingController();
  final moveAnimation = MoveAnimationController();

  void queuePremove(String square) {
    if (ended) return;
    if (game.get(square)?.color == human) {
      setState(() => selected = square);
    } else if (selected != null) {
      setState(() {
        premove = Premove(selected!, square);
        selected = null;
      });
    }
  }


  @override
  void initState() {
    super.initState();
    engineElo = widget.initialElo;
    startingFen = widget.initialFen;
    if (widget.initialFen != null) {
      game = c.Chess.fromFEN(widget.initialFen!);
      human = game.turn;
      flipped = human == c.Color.BLACK;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      GameSounds.instance.playStart();
      refreshAdvice();
    });
    AnalyticsService.instance.log(AnalyticsEvent.gameStarted, metadata: {
      'mode': widget.assistantMode ? 'assistant' : 'offline',
      'elo': widget.initialElo,
      'level': strengthFor(widget.initialElo).name,
    });
  }

  bool get ended => resigned || game.game_over;
  void announceResult() {
    if (!mounted || !ended || resultShown) return;
    resultShown = true;
    final won = !resigned && game.in_checkmate && game.turn != human;
    AnalyticsService.instance.log(AnalyticsEvent.gameFinished, metadata: {
      'mode': widget.assistantMode ? 'assistant' : 'offline',
      'result': won
          ? 'win'
          : resigned
              ? 'resigned'
              : game.in_checkmate
                  ? 'loss'
                  : 'draw',
      'moves': game.history.length,
      if (!resigned && !game.in_checkmate) ...drawDetail,
    });
    if (won) {
      GameSounds.instance.playVictory();
      unawaited(RatingPrompt.instance.goodMoment());
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => RokResultDialog(
        icon: Icon(won ? Icons.emoji_events_rounded : Icons.flag_outlined),
        title: LText(won
            ? 'Kazandın!'
            : resigned || game.in_checkmate
                ? 'Kaybettin'
                : 'Berabere'),
        content: LText(status),
        actions: [
          if (!won && game.history.isNotEmpty) ...[
            ShowMistakesButton(onPressed: () {
              Navigator.pop(dialogContext);
              openAnalysis(analyze: true);
            }),
            const SizedBox(height: 6),
          ],
          TextButton(
              onPressed: () => shareResult(won),
              child: const LText('Maçı paylaş')),
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const LText('Tahtayı incele')),
          if (won)
            TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  openAnalysis(analyze: true);
                },
                child: const LText('Motor analizi')),
          FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                leaveCompletedGame();
              },
              child: const LText('Menüye dön')),
        ],
      ),
    );
  }

  /// The finished game as a picture with its moves attached. It is offered
  /// from the result dialog, where the position is still the final one.
  Future<void> shareResult(bool won) async {
    final drawn = !resigned && !game.in_checkmate;
    final winner = won ? human : (human == c.Color.WHITE ? c.Color.BLACK : c.Color.WHITE);
    await shareMatch(
      context,
      fen: game.fen,
      headline: won
          ? 'Kazandın!'
          : drawn
              ? 'Berabere'
              : 'Kaybettin',
      detail: status,
      pgn: buildPgn(
        moves: game.getHistory().cast<String>(),
        result: drawn ? '1/2-1/2' : (winner == c.Color.WHITE ? '1-0' : '0-1'),
        startingFen: startingFen,
      ),
    );
  }

  void openAnalysis({bool analyze = false}) {
    final replay =
        startingFen == null ? c.Chess() : c.Chess.fromFEN(startingFen!);
    final moves = <Map<String, dynamic>>[];
    for (final san in game.getHistory().cast<String>()) {
      replay.move(san);
      final played = replay.history.last.move;
      moves.add({
        'san': san,
        'uci': '${played.fromAlgebraic}${played.toAlgebraic}'
            '${played.promotion?.name ?? ''}',
        'fen_after': replay.fen,
      });
    }
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => GameReviewScreen(
                  game: const {},
                  playerColor: human,
                  localMoves: moves,
                  initialFen: startingFen,
                  analyze: analyze,
                )));
  }

  // maybePop would be caught by this screen's own PopScope; leaving on
  // purpose should not have to answer the guard meant for stray swipes.
  void leaveCompletedGame() => Navigator.of(context).pop();

  /// Why a drawn game was drawn, for analytics. A stalemate also says who gave
  /// it: a player who keeps stalemating the computer is winning and cannot
  /// finish, which is a different problem from holding on for a draw.
  Map<String, dynamic> get drawDetail {
    if (game.in_stalemate) {
      return {
        'reason': 'stalemate',
        'by': game.turn == human ? 'computer' : 'player',
      };
    }
    if (game.insufficient_material) return {'reason': 'material'};
    if (game.in_threefold_repetition) return {'reason': 'repetition'};
    return {'reason': 'fifty_moves'};
  }

  String get status {
    if (error != null) return error!;
    if (resigned) return 'Oyun bitti · Teslim oldun';
    if (game.in_checkmate) {
      return game.turn == human
          ? 'Şah mat · Bilgisayar kazandı'
          : 'Şah mat · Kazandın!';
    }
    if (game.in_stalemate) return 'Beraberlik · Pat';
    if (game.insufficient_material) return 'Beraberlik · Yetersiz taş';
    if (game.in_threefold_repetition) return 'Beraberlik · Üç konum tekrarı';
    if (game.in_draw) return 'Beraberlik · 50 hamle kuralı';
    if (thinking) return 'Bilgisayar düşünüyor…';
    return '${game.turn == human ? 'Sıra sende' : 'Bilgisayarın sırası'}${game.in_check ? ' · Şah!' : ''}';
  }

  bool get lastMoveCaptured =>
      game.history.isNotEmpty && game.history.last.move.captured != null;

  void refresh() {
    notation = game.getHistory().cast<String>();
    last = game.history.isEmpty ? null : game.history.last.move;
    selected = null;
    dragFrom = null;
    dragPosition = null;
    targets = [];
  }

  Future<void> ai() async {
    if (ended || game.turn == human || thinking) return;
    final ticket = generation;
    setState(() {
      thinking = true;
      error = null;
    });
    try {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted || ticket != generation) return;
      final evaluation = widget.evaluate != null
          ? await widget.evaluate!(game.fen, strengthFor(engineElo))
          : await DeviceEngine.instance
              .evaluate(game.fen, strength: strengthFor(engineElo));
      final move = evaluation.move;
      if (!mounted || ticket != generation) return;
      var moved = false;
      setState(() {
        if (move != null) {
          game.move({
            'from': move.substring(0, 2),
            'to': move.substring(2, 4),
            if (move.length > 4) 'promotion': move[4]
          });
          moved = true;
        }
        assistantAdvice = null;
        thinking = false;
        refresh();
      });
      if (moved) {
        GameSounds.instance
            .playMove(capture: lastMoveCaptured, check: game.in_check);
      }
      announceResult();
      unawaited(refreshAdvice());
      final queued = premove;
      premove = null;
      if (!ended && queued != null) {
        final next = queued.resolve(game);
        if (next != null) {
          setState(() {
            game.move(next);
            refresh();
          });
          GameSounds.instance
              .playMove(capture: lastMoveCaptured, check: game.in_check);
          await ai();
          announceResult();
        }
      }
    } catch (_) {
      if (!mounted || ticket != generation) return;
      setState(() {
        thinking = false;
        error = 'Hamle hesaplanamadı. Tekrar deneyin.';
      });
    }
  }

  Future<void> tap(String square) async {
    if (ended) return;
    if (thinking || game.turn != human) {
      queuePremove(square);
      return;
    }
    premove = null;
    final candidates = targets.where((m) => m.toAlgebraic == square).toList();
    if (candidates.isNotEmpty) {
      var move = candidates.first;
      if (move.promotion != null) {
        final ticket = generation;
        final promotion = await askPromotion(context, human);
        if (!mounted || ticket != generation || promotion == null) return;
        move = candidates.firstWhere((m) => m.promotion?.name == promotion);
      }
      setState(() {
        game.move(move);
        assistantAdvice = null;
        refresh();
      });
      GameSounds.instance
          .playMove(capture: lastMoveCaptured, check: game.in_check);
      await ai();
      announceResult();
      return;
    }
    setState(() {
      selected = game.get(square)?.color == human && selected != square
          ? square
          : null;
      targets =
          selected == null ? [] : game.generate_moves({'square': selected});
    });
  }

  Future<void> newGame() async {
    var nextDifficulty = engineElo;
    var nextColor = human;
    final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
            builder: (context, update) => RokDialog(
                  title: const LText('Yeni bir oyun'),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const LText('Rakibin seviyesi'),
                        DropdownButton<int>(
                            isExpanded: true,
                            value: nextDifficulty,
                            // The rungs below Stockfish's floor have no rating
                            // to print, so every row is named instead and the
                            // rated ones carry their number alongside.
                            items: engineStrengths
                                .map((s) => DropdownMenuItem(
                                    value: s.id,
                                    child: LText(s.isRated
                                        ? '${s.name} · ${s.id}'
                                        : s.name)))
                                .toList(),
                            onChanged: (d) =>
                                update(() => nextDifficulty = d!)),
                        const SizedBox(height: 16),
                        const LText('Taş rengin'),
                        DropdownButton<c.Color>(
                            isExpanded: true,
                            value: nextColor,
                            items: const [
                              DropdownMenuItem(
                                  value: c.Color.WHITE,
                                  child: LText('Beyaz · İlk hamle sende')),
                              DropdownMenuItem(
                                  value: c.Color.BLACK,
                                  child: LText('Siyah · Bilgisayar başlar'))
                            ],
                            onChanged: (v) => update(() => nextColor = v!)),
                        const SizedBox(height: 12),
                        const LText(
                            'Motor güç ayarıdır; en alttaki seviyelerin derecesi yoktur. Mevcut oyun sıfırlanır.',
                            style: TextStyle(fontSize: 12)),
                      ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const LText('Vazgeç')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const LText('Oyuna başla'))
                  ],
                )));
    if (!mounted || accepted != true) return;
    if (widget.assistantMode) {
      if (!await checkDailyFeature(context, DailyFeature.assistantGame,
          limits: widget.limits)) {
        return;
      }
      if (!mounted) return;
    }
    setState(() {
      generation++;
      game = c.Chess();
      assistantClaimed = false;
      premove = null;
      startingFen = null;
      human = nextColor;
      engineElo = nextDifficulty;
      flipped = human == c.Color.BLACK;
      thinking = false;
      resigned = false;
      resultShown = false;
      error = null;
      assistantAdvice = null;
      refresh();
    });
    GameSounds.instance.playStart();
    AnalyticsService.instance.log(AnalyticsEvent.gameStarted, metadata: {
      'mode': widget.assistantMode ? 'assistant' : 'offline',
      'elo': engineElo,
      'level': strengthFor(engineElo).name,
      'restart': true,
    });
    await ai();
    await refreshAdvice();
  }

  void undo() {
    premove = null;
    if (game.history.isEmpty) return;
    setState(() {
      generation++;
      thinking = false;
      resigned = false;
      resultShown = false;
      error = null;
      assistantAdvice = null;
      game.undo_move();
      if (game.turn != human && game.history.isNotEmpty) game.undo_move();
      refresh();
    });
    ai().then((_) => refreshAdvice());
  }

  Future<void> resign() async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (context) => RokDialog(
                title: const LText('Teslim olmak istiyor musun?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const LText('Devam et')),
                  FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const LText('Teslim ol'))
                ]));
    if (!mounted || yes != true) return;
    setState(() {
      generation++;
      thinking = false;
      resigned = true;
      selected = null;
      targets = [];
    });
    announceResult();
  }

  @override
  void dispose() {
    generation++;
    drawing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A drag that starts near the left edge is also iOS's back gesture, so
    // reaching for a piece there threw the player out of the game. Leaving
    // goes through the board's own button instead.
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _confirmLeave();
        },
        child: _scaffold(context));
  }

  Future<void> _confirmLeave() async {
    if (ended) {
      leaveCompletedGame();
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialog) => RokDialog(
        title: const LText('Maçtan çık'),
        content: const LText('Bu maç kaydedilmeyecek. Çıkmak istiyor musun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const LText('Devam et')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const LText('Çık')),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff3b1e0f),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xff4b2714),
          image: DecorationImage(
            image: AssetImage('lib/images/wood/background.png'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Color(0x18000000), BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Stack(children: [
            LayoutBuilder(builder: (context, box) {
              final boardSize = math.max(
                0.0,
                math.min(box.maxWidth, box.maxHeight - 154),
              );
              final showTurn =
                  !ended && !thinking && error == null && game.turn == human;
              return Padding(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 42,
                    child: Center(
                      child: ended
                          ? LText(status,
                              style: const TextStyle(
                                  color: Color(0xfff3eee7),
                                  fontWeight: FontWeight.bold))
                          : error != null
                              ? _RetryIndicator(message: error!, onRetry: ai)
                          : premove != null
                              ? PremoveIndicator(
                                  move: premove!,
                                  onCancel: () =>
                                      setState(() => premove = null))
                              : showTurn
                                  ? const _TurnIndicator()
                                  : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: SizedBox(
                      width: boardSize,
                      height: boardSize,
                      child: Stack(children: [
                        Positioned.fill(
                            child: BoardAnnotations(
                                controller: drawing,
                                flipped: flipped,
                                child: boardWidget())),
                        if (assistantAdvice != null && assistantOpen)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                key: const ValueKey('assistant-arrow'),
                                painter: _MoveArrowPainter(
                                  from: assistantAdvice!.from,
                                  to: assistantAdvice!.to,
                                  flipped: flipped,
                                ),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  ),
                  if (widget.assistantMode)
                    Expanded(
                        child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                            child: Align(
                                alignment: Alignment.topCenter,
                                child: _assistantStrip())))
                  else
                    const Expanded(
                      child: SingleChildScrollView(
                        reverse: true,
                        padding: EdgeInsets.fromLTRB(12, 8, 12, 6),
                        child: FirstUseTip(
                          id: 'board_tools',
                          icon: Icons.draw_outlined,
                          message:
                              'Kalem simgesiyle tahtaya ok ve işaret çizebilirsin. Sıra rakipteyken hamleni seçersen ön hamle olarak sıraya girer.',
                        ),
                      ),
                    ),
                  // The way out stands beside the inspection button rather
                  // than above it: a row of its own would cost the board
                  // height, and the board must not move when a game ends.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (ended) ...[
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: TextButton.icon(
                                onPressed: leaveCompletedGame,
                                icon: const Icon(Icons.arrow_back),
                                label: const LText('Menüye dön', maxLines: 1),
                                style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xfff3eee7)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _InspectionButton(onPressed: openReview),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ]),
              );
            }),
            Positioned(
                top: 8, left: 2, child: BoardDrawingTools(controller: drawing)),
          ]),
        ),
      ),
    );
  }

  /// Keeps the balloon talking by itself. Called after every position
  /// change, so the player never has to ask; the first comment of a game
  /// is what spends the daily use.
  Future<void> refreshAdvice() async {
    if (!widget.assistantMode || assistantNotice != null) return;
    if (ended || thinking || game.turn != human) return;
    if (_assistantBusy) return;
    setState(() => _assistantBusy = true);
    final requestedGame = game;
    final ticket = generation;
    try {
      if (!assistantClaimed) {
        bool granted;
        try {
          granted = await claimDailyFeature(context, DailyFeature.assistantGame,
              limits: widget.limits);
        } catch (_) {
          // The commentary now starts on its own, so a counter that cannot
          // be reached must not take the board down with it. Same rule as
          // the counter's own: when it cannot be checked, play goes on.
          granted = true;
        }
        if (!granted) {
          if (mounted) {
            setState(() => assistantNotice = 'Bugünlük asistan hakkın doldu.');
          }
          return;
        }
        if (!mounted || ticket != generation) return;
        assistantClaimed = true;
        AnalyticsService.instance.log(AnalyticsEvent.assistantUsed,
            metadata: {'mode': 'offline'});
      }
      final fen = game.fen;
      // The assistant asks the same engine the opponent uses, but without
      // the strength limit: its job is the best move, not a fair one. One
      // search answers the whole balloon — the move and the line after it.
      final advice = await ChessEngine().explain(game, line: (fen) async {
        // The advice is the best line in the position, not a move the
        // weakened opponent would make, so no strength is passed.
        final evaluation = widget.evaluate != null
            ? await widget.evaluate!(fen, strengthFor(3190))
            : await DeviceEngine.instance.evaluate(fen, milliseconds: 700);
        return evaluation.pv.isNotEmpty
            ? evaluation.pv
            : [if (evaluation.move != null) evaluation.move!];
      });
      if (!mounted ||
          ticket != generation ||
          !identical(game, requestedGame) ||
          game.fen != fen) {
        return;
      }
      setState(() => assistantAdvice = advice);
    } finally {
      if (mounted) setState(() => _assistantBusy = false);
    }
  }

  /// What the balloon says right now, which is not always a suggestion.
  AssistantStrip _assistantStrip() {
    final advice = assistantAdvice;
    final headline = assistantNotice ??
        (ended
            ? status
            : thinking
                ? 'Rakip düşünüyor…'
                : advice != null
                    ? 'Şimdi ${advice.move} oyna.'
                    : 'Konumu inceliyorum…');
    return AssistantStrip(
      key: const ValueKey('assistant-strip'),
      open: assistantOpen,
      onToggle: () => setState(() => assistantOpen = !assistantOpen),
      headline: headline,
      detail: assistantNotice == null && !ended ? advice?.secondSentence : null,
      variation: assistantNotice == null && !ended && advice != null
          ? advice.variation
          : const [],
      move: assistantNotice == null && !ended ? advice?.move : null,
      thinking: _assistantBusy || thinking,
    );
  }

  Future<void> openReview() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Colors.black.withValues(alpha: .68),
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => reviewSheet(sheetContext),
    );
  }

  Widget boardWidget() => RokBoardFrame(
        child: LayoutBuilder(builder: (context, boardBox) {
          String squareAt(Offset position) {
                final column =
                    (position.dx / (boardBox.maxWidth / 8)).floor().clamp(0, 7);
                final row = (position.dy / (boardBox.maxHeight / 8))
                    .floor()
                    .clamp(0, 7);
                final displayIndex = row * 8 + column;
                final index = flipped ? 63 - displayIndex : displayIndex;
                return '${'abcdefgh'[index % 8]}${8 - index ~/ 8}';
              }

              return Listener(
                onPointerDown: (event) {
                  if (event.buttons != 1) return;
                  final square = squareAt(event.localPosition);
                  moveAnimation.clearSkip();
                  if (!ended && game.get(square)?.color == human) {
                    setState(() {
                      dragFrom = square;
                      dragPosition = event.localPosition;
                    });
                  }
                },
                onPointerMove: (event) {
                  if (dragFrom != null) {
                    setState(() => dragPosition = event.localPosition);
                  }
                },
                onPointerCancel: (_) {
                  if (dragFrom != null) {
                    setState(() {
                      dragFrom = null;
                      dragPosition = null;
                    });
                  }
                },
                onPointerUp: (event) async {
                  final from = dragFrom;
                  setState(() {
                    dragFrom = null;
                    dragPosition = null;
                  });
                  if (from == null || ended) {
                    return;
                  }
                  if (event.localPosition.dx < 0 ||
                      event.localPosition.dy < 0 ||
                      event.localPosition.dx >= boardBox.maxWidth ||
                      event.localPosition.dy >= boardBox.maxHeight) {
                    return;
                  }
                  final to = squareAt(event.localPosition);
                  if (from == to) return;
                  if (thinking || game.turn != human) {
                    selected = from;
                    queuePremove(to);
                    return;
                  }
                  setState(() {
                    selected = from;
                    targets = game.generate_moves({'square': from});
                  });
                  moveAnimation.skipNextTo(to);
                  await tap(to);
                },
                child: Stack(children: [
                  AnimatedBoardPieces(
                    position: boardPosition(game),
                    flipped: flipped,
                    controller: moveAnimation,
                    pieceBuilder: (square) => _piece(game.get(square)!),
                    capturedPieceBuilder: _piece,
                    builder: (context, hidden) => GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 64,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 8,
                      ),
                      itemBuilder: (context, i) {
                        final index = flipped ? 63 - i : i;
                        final file = index % 8, rank = 8 - index ~/ 8;
                        final square = '${'abcdefgh'[file]}$rank';
                        final piece = game.get(square);
                        final legal =
                            targets.any((m) => m.toAlgebraic == square);
                        final recent = last?.fromAlgebraic == square ||
                            last?.toAlgebraic == square;
                        final check = piece?.type == c.PieceType.KING &&
                            piece?.color == game.turn &&
                            game.in_check;
                        final isLight = (index ~/ 8 + file).isEven;
                        final skin = boardSkin;
                        final base = skin.base(isLight);
                        final overlay = check
                            ? skin.checkOverlay
                            : selected == square
                                ? skin.selectedOverlay
                                : premove?.from == square ||
                                        premove?.to == square
                                    ? skin.premoveOverlay
                                    : recent
                                        ? skin.lastMove
                                        : Colors.transparent;
                        return Semantics(
                            label:
                                '$square ${piece == null ? 'boş' : '${piece.color == c.Color.WHITE ? 'beyaz' : 'siyah'} ${piece.type.name}'}',
                            button: true,
                            child: GestureDetector(
                              key: ValueKey('square-$square'),
                              onTap: () => tap(square),
                              child: BoardSquareSurface(
                                  skin: skin,
                                  isLight: isLight,
                                  pieceIsLight: piece == null
                                      ? null
                                      : piece.color == c.Color.WHITE,
                                  seed: index + (isLight ? 100 : 200),
                                  base: base,
                                  overlay: overlay,
                                  child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        if (piece != null &&
                                            !hidden.contains(square) &&
                                            !(dragFrom == square &&
                                                dragPosition != null))
                                          _piece(piece),
                                        if (legal)
                                          Container(
                                              width: piece == null ? 12 : null,
                                              height: piece == null ? 12 : null,
                                              margin: const EdgeInsets.all(2),
                                              decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: piece == null
                                                      ? skin.legalDot
                                                      : null,
                                                  border: piece != null
                                                      ? Border.all(
                                                          color: skin.legalRing,
                                                          width: 3)
                                                      : null)),
                                        if (i % 8 == 0)
                                          Positioned(
                                              top: 2,
                                              left: 3,
                                              child: LText('$rank',
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: skin
                                                          .coordOn(isLight)))),
                                        if (i >= 56)
                                          Positioned(
                                              bottom: 1,
                                              right: 3,
                                              child: LText('abcdefgh'[file],
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: skin
                                                          .coordOn(isLight)))),
                                      ])),
                            ));
                      },
                    ),
                  ),
                  if (dragFrom != null && dragPosition != null)
                    Positioned(
                      key: const ValueKey('dragged-piece'),
                      left: dragPosition!.dx - boardBox.maxWidth / 16,
                      top: dragPosition!.dy - boardBox.maxHeight / 16,
                      width: boardBox.maxWidth / 8,
                      height: boardBox.maxHeight / 8,
                      child: IgnorePointer(
                        child: _piece(game.get(dragFrom!)!),
                      ),
                    ),
                ]),
              );
        }),
      );

  Widget _piece(c.Piece piece) => BoardPiece(piece, padding: 1, scale: 1.14);

  Widget reviewSheet(BuildContext sheetContext) {
    final screenHeight = MediaQuery.sizeOf(sheetContext).height;
    return Container(
      height: math.min(520, screenHeight * .58),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
      decoration: const BoxDecoration(
        color: Color(0xff2a1a10),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Colors.black38, blurRadius: 22, offset: Offset(0, -6))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Center(
          child: Container(
            width: 52,
            height: 5,
            decoration: BoxDecoration(
                color: const Color(0xffb9aea5),
                borderRadius: BorderRadius.circular(99)),
          ),
        ),
        const SizedBox(height: 7),
        Row(children: [
          const Icon(Icons.manage_search_rounded,
              size: 30, color: rokBone),
          const SizedBox(width: 9),
          const LText('İNCELEME',
              style: TextStyle(
                  color: rokBone,
                  fontFamily: 'serif',
                  fontSize: 19,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700)),
          const Spacer(),
          TextButton.icon(
            onPressed: () => Navigator.pop(sheetContext),
            icon: const Icon(Icons.close, size: 20),
            label: const LText('Kapat'),
          ),
        ]),
        const Divider(height: 20, color: Color(0xff6d6356)),
        if (game.turn != human || ended || error != null) ...[
          LText(status,
              style: const TextStyle(
                  color: Color(0xffd9b77e), fontWeight: FontWeight.w600)),
          const SizedBox(height: 9),
        ],
        Row(children: [
          const Icon(Icons.receipt_long_outlined,
              size: 23, color: rokBone),
          const SizedBox(width: 9),
          const Expanded(
            child: LText('Hamle geçmişi',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          IconButton(
            key: const ValueKey('new-game'),
            tooltip: tr(context, 'Yeni oyun'),
            onPressed: () {
              Navigator.pop(sheetContext);
              newGame();
            },
            icon: const Icon(Icons.restart_alt_rounded, size: 21),
          ),
          IconButton(
            tooltip: tr(context, 'PGN kopyala'),
            onPressed: notation.isEmpty ? null : copyPgn,
            icon: const Icon(Icons.copy_rounded, size: 20),
          ),
        ]),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x33000000),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xff6d6356)),
            ),
            child: notation.isEmpty
                ? const Center(
                    child: LText('Henüz hamle yapılmadı',
                        style: TextStyle(color: Color(0xffb9aea5))))
                : ListView.builder(
                    itemCount: (notation.length + 1) ~/ 2,
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(children: [
                        SizedBox(
                          width: 34,
                          child: LText('${i + 1}.',
                              style: const TextStyle(color: Color(0xffb9aea5))),
                        ),
                        Expanded(child: LText(notation[i * 2])),
                        Expanded(
                          child: LText(i * 2 + 1 < notation.length
                              ? notation[i * 2 + 1]
                              : '…'),
                        ),
                      ]),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(
            child: _ReviewAction(
              icon: Icons.undo_rounded,
              label: 'Geri al',
              enabled: game.history.isNotEmpty,
              onPressed: () {
                Navigator.pop(sheetContext);
                undo();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ReviewAction(
              icon: Icons.sync_rounded,
              label: 'Tahtayı çevir',
              onPressed: () {
                Navigator.pop(sheetContext);
                setState(() => flipped = !flipped);
              },
            ),
          ),
          const SizedBox(width: 8),
          // Once the result dialog is gone it never comes back, so the
          // sheet carries whichever of the two the game still allows:
          // resigning while it runs, the engine's reading once it is over.
          Expanded(
            child: ended
                ? _ReviewAction(
                    icon: Icons.insights_rounded,
                    label: 'Motor analizi',
                    enabled: notation.isNotEmpty,
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      openAnalysis(analyze: true);
                    },
                  )
                : _ReviewAction(
                    icon: Icons.flag_rounded,
                    label: 'Teslim ol',
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      resign();
                    },
                  ),
          ),
        ]),
      ]),
    );
  }

  Future<void> copyPgn() async {
    await Clipboard.setData(ClipboardData(text: game.pgn()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LText('PGN panoya kopyalandı')));
    }
  }
}

/// The engine did not answer. Without this the board just sits there: it is
/// the computer's turn, nothing is thinking, and nothing says so.
class _RetryIndicator extends StatelessWidget {
  const _RetryIndicator({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: TextButton.icon(
          key: const ValueKey('engine-retry'),
          style: TextButton.styleFrom(
              backgroundColor: const Color(0xff684221),
              foregroundColor: const Color(0xffffe2a9),
              side: const BorderSide(color: Color(0xffd8aa5c)),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 17)),
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: LText(message),
        ),
      );
}

class _TurnIndicator extends StatelessWidget {
  const _TurnIndicator();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xff684221),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xffd8aa5c)),
          boxShadow: const [
            BoxShadow(
                color: Colors.black38, blurRadius: 8, offset: Offset(0, 3))
          ],
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.circle, size: 8, color: Color(0xffffd889)),
          SizedBox(width: 9),
          LText('Sıra sende',
              style: TextStyle(
                  color: Color(0xffffe2a9),
                  fontFamily: 'serif',
                  fontWeight: FontWeight.w600,
                  letterSpacing: .4)),
        ]),
      );
}

class _InspectionButton extends StatelessWidget {
  const _InspectionButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xff8b5c2d), Color(0xff573018)]),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xffd0a259)),
          boxShadow: const [
            BoxShadow(
                color: Colors.black45, blurRadius: 11, offset: Offset(0, 5))
          ],
        ),
        child: TextButton.icon(
          key: const ValueKey('inspection'),
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xffffd991),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          ),
          icon: const Icon(Icons.manage_search_rounded, size: 22),
          label: const LText('İNCELEME',
              style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 13,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w700)),
        ),
      );
}

class _ReviewAction extends StatelessWidget {
  const _ReviewAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: rokBone,
          disabledForegroundColor: const Color(0xff8a8077),
          backgroundColor: const Color(0x33000000),
          side: const BorderSide(color: Color(0xff6d6356)),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
        ),
        icon: Icon(icon, size: 20),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: LText(label, maxLines: 1),
        ),
      );
}

class _MoveArrowPainter extends CustomPainter {
  const _MoveArrowPainter({
    required this.from,
    required this.to,
    required this.flipped,
  });

  final String from;
  final String to;
  final bool flipped;

  Offset _center(String square, Size size) {
    const boardInset = 7.0;
    final squareSize = (size.width - boardInset * 2) / 8;
    final file = 'abcdefgh'.indexOf(square[0]);
    final rank = int.parse(square[1]);
    final column = flipped ? 7 - file : file;
    final row = flipped ? rank - 1 : 8 - rank;
    return Offset(
      boardInset + (column + .5) * squareSize,
      boardInset + (row + .5) * squareSize,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final start = _center(from, size);
    final end = _center(to, size);
    final direction = end - start;
    if (direction.distance == 0) return;
    final unit = direction / direction.distance;
    final shortenedEnd = end - unit * (size.width / 34);
    final width = math.max(7.0, size.width / 42);
    final paint = Paint()
      ..color = const Color(0xd96c7074)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(start, shortenedEnd, paint);

    final normal = Offset(-unit.dy, unit.dx);
    final headLength = size.width / 18;
    final headWidth = size.width / 25;
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - unit.dx * headLength + normal.dx * headWidth,
        end.dy - unit.dy * headLength + normal.dy * headWidth,
      )
      ..lineTo(
        end.dx - unit.dx * headLength - normal.dx * headWidth,
        end.dy - unit.dy * headLength - normal.dy * headWidth,
      )
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xe66c7074)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _MoveArrowPainter oldDelegate) =>
      oldDelegate.from != from ||
      oldDelegate.to != to ||
      oldDelegate.flipped != flipped;
}

/// One rung of the engine's strength, named for what it plays like.
/// The strength rungs, as rows. Shared by the standalone sheet and the step
/// inside the home menu's play sheet, so both offer the same choice.
class StrengthOptions extends StatelessWidget {
  const StrengthOptions({super.key, required this.onPick});

  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => ListView.separated(
        shrinkWrap: true,
        itemCount: engineStrengths.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, index) {
          final strength = engineStrengths[index];
          return RokSheetRow(
            key: ValueKey('elo-${strength.id}'),
            title: strength.name,
            subtitle: strength.description,
            onTap: () => onPick(strength.id),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xffd9b77e),
                borderRadius: BorderRadius.circular(99),
              ),
              child: LText(strengthBadge(strength),
                  style: const TextStyle(
                      color: Color(0xff241a12),
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
            ),
          );
        },
      );
}

const strengthNote =
    'Motor güç ayarıdır; en alttaki seviyelerin derecesi yoktur.';

class _StrengthSheet extends StatelessWidget {
  const _StrengthSheet();

  @override
  Widget build(BuildContext context) => RokSheet(
        icon: Icons.memory_rounded,
        title: 'RAKİP GÜCÜ',
        note: strengthNote,
        child: StrengthOptions(
            onPick: (elo) => Navigator.pop(context, elo)),
      );
}
