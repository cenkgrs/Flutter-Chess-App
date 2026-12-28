import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import 'rok_style.dart';

/// The one brass thing on a screen: the button it is there for.
class BrassButton extends StatelessWidget {
  const BrassButton(
      {super.key,
      required this.label,
      required this.onTap,
      this.icon,
      this.height = 52});

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: height,
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: rokBrass,
            foregroundColor: rokInk,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onPressed: onTap,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[
                Icon(icon, size: 22, color: rokInk),
                const SizedBox(width: 8),
              ],
              LText(label,
                  maxLines: 1,
                  style: const TextStyle(
                      color: rokInk,
                      fontSize: 16,
                      height: 20 / 16,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );
}
