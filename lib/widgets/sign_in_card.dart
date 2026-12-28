import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import 'brass_button.dart';
import 'rok_style.dart';

/// Asks a guest to sign in: what they get, and a button as wide as the page.
class SignInCard extends StatelessWidget {
  const SignInCard({super.key, required this.offer, required this.onSignIn});

  final String offer;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        LText(offer,
            textAlign: TextAlign.center,
            style: RokText.body.copyWith(color: rokBone, fontSize: 15.5)),
        const SizedBox(height: 16),
        BrassButton(
            key: const ValueKey('guest-sign-in'),
            label: 'Giriş yap',
            onTap: onSignIn),
      ]);
}
