import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';

import '../backend/app_backend.dart';
import '../l10n/app_language.dart';
import '../theme/board_theme.dart';
import '../widgets/rok_style.dart';
import '../widgets/sign_in_card.dart';
import 'auth_screen.dart';

/// Stands in for a screen that has nothing to show without an account. The
/// server refuses these to a guest, which the screen itself could only report
/// as a failure to load.
class SignInGate extends StatefulWidget {
  const SignInGate(
      {super.key,
      required this.piece,
      required this.title,
      required this.reason,
      required this.child});

  final c.PieceType piece;
  final String title, reason;
  final Widget child;

  static Widget rankings(Widget child) => SignInGate(
      piece: c.PieceType.KING,
      title: 'Oyuncu sıralaması',
      reason: 'Sıralamayı görmek ve puan kazanmak için giriş yap.',
      child: child);

  static Widget friends(Widget child) => SignInGate(
      piece: c.PieceType.KNIGHT,
      title: 'Arkadaşlar',
      reason: 'Arkadaş eklemek ve onları maça davet etmek için giriş yap.',
      child: child);

  @override
  State<SignInGate> createState() => _SignInGateState();
}

class _SignInGateState extends State<SignInGate> {
  Future<void> _signIn() async {
    await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (AppBackend.currentUser != null) return widget.child;
    return RokScaffold(
      appBar: AppBar(title: LText(widget.title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox.square(
                  dimension: 132,
                  child: BoardPiece(c.Piece(widget.piece, c.Color.WHITE),
                      padding: 0)),
              const SizedBox(height: 18),
              SignInCard(offer: widget.reason, onSignIn: _signIn),
            ]),
          ),
        ),
      ),
    );
  }
}
