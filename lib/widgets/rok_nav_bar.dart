import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import 'rok_style.dart';

class RokNavItem {
  const RokNavItem(
      {required this.icon, required this.activeIcon, required this.label});
  final IconData icon, activeIcon;
  final String label;
}

/// The bar at the bottom of the main screens. The chosen tab rises out of it
/// as a circle in a notch, and both slide to the next one picked.
class RokNavBar extends StatelessWidget {
  const RokNavBar(
      {super.key,
      required this.currentIndex,
      required this.onTap,
      required this.items});

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<RokNavItem> items;

  static const _barHeight = 62.0;
  static const _circle = 54.0;

  /// How far the circle's centre sits above the bar's top edge.
  static const _lift = 10.0;
  static const _gap = 5.0;

  /// The bar with the part of the home indicator's area it does not need. A
  /// full inset under the labels reads as dead space.
  static double heightFor(double bottomInset) =>
      _barHeight + math.max(0, bottomInset - 12);

  /// What a screen has to keep clear at its bottom, circle included.
  static double clearanceFor(double bottomInset) =>
      heightFor(bottomInset) + _lift + _circle / 2 + 4;

  @override
  Widget build(BuildContext context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1)),
        child: SizedBox(
          height: heightFor(MediaQuery.viewPaddingOf(context).bottom),
          child: LayoutBuilder(builder: (context, box) {
            final slot = box.maxWidth / items.length;
            return TweenAnimationBuilder<double>(
              tween: Tween(end: slot * (currentIndex + .5)),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              builder: (context, centre, _) =>
                  Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                    child: CustomPaint(painter: _BarPainter(centre))),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                        child: _Tab(
                            key: ValueKey('tab-$i'),
                            item: items[i],
                            selected: i == currentIndex,
                            onTap: () => onTap(i))),
                ]),
                Positioned(
                  left: centre - _circle / 2,
                  top: -_lift - _circle / 2,
                  child: IgnorePointer(
                      child: Container(
                    width: _circle,
                    height: _circle,
                    decoration: const BoxDecoration(
                        color: rokBone,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Color(0x66000000),
                              blurRadius: 12,
                              offset: Offset(0, 5))
                        ]),
                    child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Icon(items[currentIndex].activeIcon,
                            key: ValueKey(currentIndex),
                            size: 26,
                            color: const Color(0xff2a1a10))),
                  )),
                ),
              ]),
            );
          }),
        ),
      );
}

class _Tab extends StatelessWidget {
  const _Tab(
      {super.key,
      required this.item,
      required this.selected,
      required this.onTap});
  final RokNavItem item;
  final bool selected;
  final VoidCallback onTap;

  static const _muted = Color(0xffb9aea5);

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: tr(context, item.label),
        excludeSemantics: true,
        // Without this the reader could name the tab but not open it.
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            height: RokNavBar._barHeight,
            child: Column(children: [
              const SizedBox(height: 10),
              // The chosen tab's icon is in the circle above.
              AnimatedOpacity(
                  opacity: selected ? 0 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(item.icon, size: 24, color: _muted)),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: LText(item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? rokBone : _muted)),
              ),
            ]),
          ),
        ),
      );
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.centre);
  final double centre;

  @override
  void paint(Canvas canvas, Size size) {
    final host = Offset.zero & size;
    final notched = const CircularNotchedRectangle().getOuterPath(
        host,
        Rect.fromCircle(
            center: Offset(centre, -RokNavBar._lift),
            radius: RokNavBar._circle / 2 + RokNavBar._gap));
    const corner = Radius.circular(22);
    final bar = Path.combine(
        PathOperation.intersect,
        notched,
        Path()
          ..addRRect(RRect.fromRectAndCorners(host,
              topLeft: corner, topRight: corner)));
    canvas.drawPath(
        bar.shift(const Offset(0, -2)),
        Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawPath(bar, Paint()..color = const Color(0xff2a1a10));
    canvas.drawPath(
        bar,
        Paint()
          ..color = const Color(0x99806e5c)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.centre != centre;
}
