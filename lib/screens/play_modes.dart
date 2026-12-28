import 'package:flutter/material.dart';

import '../backend/app_backend.dart';
import '../l10n/app_language.dart';
import '../online/time_control.dart';
import '../prototype/play_screen.dart';
import '../widgets/rok_style.dart';
import 'auth_screen.dart';
import 'friend_room_screen.dart';
import 'matchmaking_screen.dart';

/// Starting a game, for the home card and the play page alike.
abstract final class PlayModes {
  /// The ways to start a game, and whatever that choice needs next, all in
  /// one sheet. Picking a mode used to close it and open another, so changing
  /// your mind meant starting over.
  static void choose(BuildContext context, {PlayStep? only}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheet) => _PlayModeSheet(
        only: only,
        onOnline: (control) {
          Navigator.pop(sheet);
          online(context, control);
        },
        onFriend: () {
          Navigator.pop(sheet);
          friend(context);
        },
        onComputer: (elo) {
          Navigator.pop(sheet);
          PlayScreen.launch(context, elo: elo);
        },
      ),
    );
  }

  static Future<bool> _signedIn(BuildContext context) async =>
      AppBackend.currentUser != null ||
      await Navigator.push<bool>(
              context, MaterialPageRoute(builder: (_) => const AuthScreen())) ==
          true;

  static Future<void> online(BuildContext context, TimeControl control) async {
    if (!await _signedIn(context) || !context.mounted) return;
    await Navigator.push<void>(context,
        MaterialPageRoute(builder: (_) => MatchmakingScreen(control: control)));
  }

  static Future<void> friend(BuildContext context) async {
    if (!await _signedIn(context) || !context.mounted) return;
    await Navigator.push<void>(
        context, MaterialPageRoute(builder: (_) => const FriendRoomScreen()));
  }
}

class _PlayModeSheet extends StatefulWidget {
  const _PlayModeSheet({
    required this.onOnline,
    required this.onFriend,
    required this.onComputer,
    this.only,
  });

  /// Opens at this step and stays there, for a page that already offered the
  /// choice the sheet would start with.
  final PlayStep? only;

  final ValueChanged<TimeControl> onOnline;
  final VoidCallback onFriend;
  final ValueChanged<int> onComputer;

  @override
  State<_PlayModeSheet> createState() => _PlayModeSheetState();
}

/// What the sheet asks.
enum PlayStep { modes, clocks, strength, friend }

class _PlayModeSheetState extends State<_PlayModeSheet> {
  late PlayStep step = widget.only ?? PlayStep.modes;

  VoidCallback? get _backOrNone => widget.only == null ? _back : null;

  void _back() => setState(() => step = PlayStep.modes);

  @override
  Widget build(BuildContext context) => switch (step) {
        PlayStep.modes => RokSheet(
            icon: Icons.sports_esports_outlined,
            title: 'Nasıl oynayalım?',
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              RokSheetRow(
                  key: const ValueKey('mode-online'),
                  icon: Icons.public_rounded,
                  title: 'Çevrimiçi oyna',
                  subtitle: 'Dereceli eşleşme',
                  onTap: () => setState(() => step = PlayStep.clocks)),
              const SizedBox(height: 10),
              RokSheetRow(
                  key: const ValueKey('mode-friend'),
                  icon: Icons.group_outlined,
                  title: 'Arkadaşla oyna',
                  subtitle: 'Oda kur veya davet kodu gir',
                  // A room needs an account. Signing in is a page of its own,
                  // so that case leaves the sheet; everyone else stays in it.
                  onTap: () => AppBackend.currentUser == null
                      ? widget.onFriend()
                      : setState(() => step = PlayStep.friend)),
              const SizedBox(height: 10),
              RokSheetRow(
                  key: const ValueKey('mode-computer'),
                  icon: Icons.memory_rounded,
                  title: 'Bilgisayara karşı oyna',
                  subtitle: 'Çevrimdışı antrenman',
                  onTap: () => setState(() => step = PlayStep.strength)),
            ]),
          ),
        PlayStep.clocks => RokSheet(
            icon: Icons.timer_outlined,
            title: 'Süre seç',
            onBack: _backOrNone,
            child: TimeControlOptions(onSelected: widget.onOnline),
          ),
        PlayStep.strength => RokSheet(
            icon: Icons.memory_rounded,
            title: 'Rakip gücü',
            note: strengthNote,
            onBack: _backOrNone,
            child: StrengthOptions(onPick: widget.onComputer),
          ),
        PlayStep.friend => RokSheet(
            icon: Icons.group_outlined,
            title: 'Arkadaşla oyna',
            onBack: _backOrNone,
            child: const FriendRoomScreen(embedded: true),
          ),
      };
}

/// The clock presets as a table: a tempo to a line, its clocks beside it.
/// Used on its own and as a step.
class TimeControlOptions extends StatelessWidget {
  const TimeControlOptions({super.key, required this.onSelected});

  final ValueChanged<TimeControl> onSelected;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: ListView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          children: [for (final pool in SpeedPool.values) _line(pool)],
        ),
      );

  Widget _line(SpeedPool pool) => Container(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            LText(pool.label, style: RokText.label),
            const SizedBox(width: 8),
            Expanded(
              child: LText(pool.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RokText.caption.copyWith(color: rokFaint)),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            for (final (i, control) in TimeControl.presets
                .where((control) => control.pool == pool)
                .indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                  child: ClockButton(
                      key: ValueKey('time-${control.label}'),
                      label: control.label,
                      onTap: () => onSelected(control))),
            ],
          ]),
        ]),
      );
}

/// A clock to play at, cut into the wood.
class ClockButton extends StatelessWidget {
  const ClockButton(
      {super.key, required this.label, required this.onTap, this.caption});

  final String label;
  final String? caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: rokSurface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: rokBorder)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: caption == null ? 46 : 60,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(label,
                          style: RokText.number.copyWith(fontSize: 17)),
                    ),
                    if (caption != null)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LText(caption!,
                            style: RokText.caption.copyWith(color: rokFaint)),
                      ),
                  ]),
            ),
          ),
        ),
      );
}
