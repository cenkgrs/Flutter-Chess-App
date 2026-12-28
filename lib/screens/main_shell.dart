import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../backend/app_backend.dart';
import '../backend/auth_repository.dart';
import '../widgets/rok_nav_bar.dart';
import 'chess_leaderboard_screen.dart';
import 'home_menu_screen.dart';
import 'play_hub_screen.dart';
import 'profile_screen.dart';
import 'puzzle_screen.dart';
import 'sign_in_gate.dart';

/// The five main screens and the bar that moves between them. Games, sheets
/// and dialogs open on the navigator above, so they cover the bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = _home;
  bool _drawerOpen = false;

  static const _home = 0;

  static const _items = [
    RokNavItem(
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
        label: 'Ana sayfa'),
    RokNavItem(
        icon: Icons.extension_outlined,
        activeIcon: Icons.extension_rounded,
        label: 'Bulmaca'),
    RokNavItem(
        icon: Icons.castle_outlined,
        activeIcon: Icons.castle_rounded,
        label: 'Oyna'),
    RokNavItem(
        icon: Icons.leaderboard_outlined,
        activeIcon: Icons.leaderboard_rounded,
        label: 'Sıralama'),
    RokNavItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    if (!AppBackend.isConfigured) return _shell(context, null);
    return StreamBuilder<AuthState>(
        stream: _auth,
        builder: (context, _) => _shell(context, AppBackend.currentUser?.id));
  }

  late final _auth = AuthRepository().changes;

  Widget _shell(BuildContext context, String? userId) {
    final media = MediaQuery.of(context);
    final inset = media.viewPadding.bottom;
    // A SafeArea inside a tab keeps clear of the bar as it would of the home
    // indicator. `viewPadding` still tells the drawer the real edge.
    final tabs = media.copyWith(
        padding: media.padding.copyWith(bottom: RokNavBar.clearanceFor(inset)));
    // Except for the menu, a tab is built when it is opened, so ratings are
    // never older than the visit. The key makes signing in or out do the same.
    final key = ValueKey('$_tab-$userId');
    return PopScope(
      canPop: _tab == _home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = _home);
      },
      child: Stack(children: [
        Positioned.fill(
          child: MediaQuery(
            data: tabs,
            child: Stack(fit: StackFit.expand, children: [
              Offstage(
                  offstage: _tab != _home,
                  child: TickerMode(
                      enabled: _tab == _home,
                      child: HomeMenuScreen(
                          onDrawerChanged: (open) =>
                              setState(() => _drawerOpen = open)))),
              if (_tab == 1) PuzzleScreen(key: key),
              if (_tab == 2) PlayHubScreen(key: key),
              if (_tab == 3)
                KeyedSubtree(
                    key: key,
                    child: SignInGate.rankings(const ChessLeaderboardScreen())),
              if (_tab == 4) ProfileScreen(key: key),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          // The menu panel is as tall as the screen; the bar gets out of its
          // way instead of covering the last row.
          child: AnimatedSlide(
            offset: Offset(0, _drawerOpen ? 1.7 : 0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: Material(
                type: MaterialType.transparency,
                child: RokNavBar(
                    currentIndex: _tab,
                    items: _items,
                    onTap: (i) {
                      if (i != _tab) setState(() => _tab = i);
                    })),
          ),
        ),
      ]),
    );
  }
}
