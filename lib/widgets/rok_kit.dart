import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import 'rok_style.dart';

export 'rok_style.dart';

/// Capitals the way the language writes them: Turkish keeps its dot.
String rokUpper(BuildContext context, String source) {
  final text = tr(context, source);
  final turkish = (AppLanguage.instance.locale?.languageCode ??
          Localizations.maybeLocaleOf(context)?.languageCode ??
          'tr') ==
      'tr';
  return (turkish ? text.replaceAll('i', 'İ').replaceAll('ı', 'I') : text)
      .toUpperCase();
}

/// The surface content sits on. Nothing is written straight onto the wood.
class RokCard extends StatelessWidget {
  const RokCard(
      {super.key,
      required this.child,
      this.onTap,
      this.padding = const EdgeInsets.all(16),
      this.accent = false,
      this.height});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// A brass edge, for the one card on a page that should be found first.
  final bool accent;
  final double? height;

  static const radius = 16.0;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: Material(
          color: rokSurface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
              side: BorderSide(
                  color: accent ? const Color(0xb3d9b77e) : rokBorder)),
          child: onTap == null
              ? Padding(padding: padding, child: child)
              : InkWell(
                  onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

/// The small capitals over a group, with room for one action beside them.
class RokOverline extends StatelessWidget {
  const RokOverline(this.text,
      {super.key, this.action, this.onAction, this.actionKey});

  final String text;
  final String? action;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 30,
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          const SizedBox(width: 4),
          Expanded(
            child: Text(rokUpper(context, text),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RokText.overline),
          ),
          if (action != null)
            InkWell(
              key: actionKey,
              onTap: onAction,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 0, 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  LText(action!,
                      style: RokText.caption.copyWith(
                          color: rokBrass, fontWeight: FontWeight.w700)),
                  const Icon(Icons.chevron_right_rounded,
                      color: rokBrass, size: 18),
                ]),
              ),
            ),
        ]),
      );
}

/// A mark in its own square, the way a row or a tile begins.
class RokIconBox extends StatelessWidget {
  const RokIconBox(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: rokSurface2,
            borderRadius: BorderRadius.circular(size * .28)),
        child: Icon(icon, color: rokBrass, size: size * .55),
      );
}

/// Rows that belong together, in one card with a line between them.
class RokGroup extends StatelessWidget {
  const RokGroup({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null) RokOverline(title!),
        RokCard(
          padding: EdgeInsets.zero,
          child: Column(children: [
            for (final (i, row) in children.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 68, color: rokBorder),
              row,
            ],
          ]),
        ),
      ]);
}

/// One row of a [RokGroup] or a card of its own: a mark, a name, a note
/// under it and what it leads to.
class RokRow extends StatelessWidget {
  const RokRow({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.subtitleKey,
    this.onTap,
    this.trailing,
    this.leading,
    this.subtitleLines = 2,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final Key? subtitleKey;
  final VoidCallback? onTap;

  /// Replaces the arrow, such as a switch.
  final Widget? trailing;

  /// Replaces the icon square.
  final Widget? leading;

  /// One, where the row has a height it must keep.
  final int subtitleLines;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
            child: Row(children: [
              if (leading != null || icon != null) ...[
                leading ?? RokIconBox(icon!),
                const SizedBox(width: 14),
              ] else
                const SizedBox(width: 4),
              Expanded(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LText(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RokText.label),
                      if (subtitle != null) ...[
                        const SizedBox(height: 1),
                        LText(subtitle!,
                            key: subtitleKey,
                            maxLines: subtitleLines,
                            overflow: TextOverflow.ellipsis,
                            style: RokText.caption),
                      ],
                    ]),
              ),
              const SizedBox(width: 8),
              trailing ??
                  const Icon(Icons.chevron_right_rounded,
                      color: rokFaint, size: 22),
            ]),
          ),
        ),
      );
}
