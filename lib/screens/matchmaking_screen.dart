import '../widgets/rok_kit.dart';
import '../l10n/app_language.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../backend/game_repository.dart';
import '../online/time_control.dart';
import 'online_game_screen.dart';

class MatchmakingScreen extends StatefulWidget {
  const MatchmakingScreen({super.key, required this.control});

  final TimeControl control;

  @override
  State<MatchmakingScreen> createState() => _MatchmakingScreenState();
}

class _MatchmakingScreenState extends State<MatchmakingScreen> {
  final _games = GameRepository();
  Timer? _poller;
  String? _gameId;
  String? _error;
  bool _leaving = false;
  bool _polling = false;
  Map<String, dynamic>? _population;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      // Re-enter an unfinished game instead of creating a second queue entry.
      final activeGame = await _games.findActiveGame();
      if (!mounted) return;
      if (activeGame != null) {
        _openGame(activeGame);
        return;
      }
      final result = await _games.joinQueue(widget.control);
      if (!mounted) return;
      if (result.gameId != null) {
        _openGame(result.gameId!);
        return;
      }
      _poller = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
      await _poll();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Eşleştirme servisine bağlanılamadı.');
      }
    }
  }

  Future<void> _poll() async {
    if (_polling || _leaving) return;
    _polling = true;
    try {
      final gameId = await _games.findActiveGame();
      if (!mounted || _leaving) return;
      if (gameId != null) {
        _poller?.cancel();
        _openGame(gameId);
        return;
      }
      final population = await _games.queuePopulation();
      if (mounted && !_leaving) setState(() => _population = population);
    } catch (_) {
      if (mounted) setState(() => _population = null);
    } finally {
      _polling = false;
    }
  }

  Future<void> _openGame(String gameId) async {
    if (!mounted || _gameId != null) return;
    setState(() => _gameId = gameId);
    await Navigator.pushReplacement<void, void>(
      context,
      MaterialPageRoute(builder: (_) => OnlineGameScreen(gameId: gameId)),
    );
  }

  Future<void> _leave() async {
    if (_leaving) return;
    setState(() => _leaving = true);
    _poller?.cancel();
    try {
      if (_gameId == null) await _games.leaveQueue();
    } finally {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: Scaffold(
          backgroundColor: const Color(0xff32180d),
          body: DecoratedBox(
            decoration: rokWood,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: _leave,
                        icon: const Icon(Icons.close_rounded),
                        color: const Color(0xfff3eee7),
                      ),
                    ),
                    const Spacer(),
                    if (_error != null)
                      const Icon(Icons.cloud_off_outlined,
                          color: Color(0xfff3eee7), size: 64)
                    else if (_gameId != null)
                      const Icon(Icons.handshake_outlined,
                          color: Color(0xfff3eee7), size: 70)
                    else
                      const SizedBox.square(
                        dimension: 62,
                        child: CircularProgressIndicator(
                          color: Color(0xfff3eee7),
                          strokeWidth: 3,
                        ),
                      ),
                    const SizedBox(height: 30),
                    LText(
                      _error != null
                          ? 'Bağlantı kurulamadı'
                          : _gameId != null
                              ? 'Rakip bulundu'
                              : 'Rakip aranıyor',
                      textAlign: TextAlign.center,
                      style: RokText.title,
                    ),
                    const SizedBox(height: 10),
                    LText(
                      _error ??
                          '${widget.control.pool.label} · ${widget.control.label}',
                      textAlign: TextAlign.center,
                      style: RokText.body.copyWith(fontSize: 15.5),
                    ),
                    if (_gameId != null) ...[
                      const SizedBox(height: 18),
                      const LText(
                        'Çevrimiçi tahta bağlantısı hazırlanıyor.',
                        style: TextStyle(color: Color(0xffb9aea5)),
                      ),
                    ],
                    if (_gameId == null && _error == null) ...[
                      const SizedBox(height: 24),
                      LText(
                        _population == null
                            ? 'Oyuncu sayısı güncelleniyor…'
                            : 'Bu sürede ${_population!['same_control']} diğer oyuncu\n'
                                'Toplam ${_population!['total']} diğer oyuncu eşleşme arıyor',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xfff3eee7), height: 1.7),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const Spacer(),
                    OutlinedButton(
                      onPressed: _leave,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: const Color(0xfff3eee7),
                        side: const BorderSide(color: Color(0xff8b7966)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child:
                          LText(_gameId == null ? 'Aramayı iptal et' : 'Kapat'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
