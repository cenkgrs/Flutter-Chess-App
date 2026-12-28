import '../l10n/app_language.dart';
import '../widgets/board_scene.dart';
import '../widgets/brass_button.dart';
import '../widgets/rok_kit.dart';
import 'package:chess/chess.dart' as c;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../backend/app_backend.dart';
import '../backend/auth_repository.dart';
import '../backend/game_repository.dart';
import '../prototype/play_screen.dart';
import '../online/time_control.dart';
import 'auth_screen.dart';
import 'chess_leaderboard_screen.dart';
import 'daily_puzzle_screen.dart';
import 'online_game_screen.dart';
import 'friends_screen.dart';
import 'play_modes.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'sign_in_gate.dart';
import 'welcome_screen.dart';
import 'subscription_screen.dart';
import 'puzzle_screen.dart';
import 'puzzle_duel_screen.dart';
import '../route_observer.dart';

class HomeMenuScreen extends StatefulWidget {
  const HomeMenuScreen({super.key, this.onDrawerChanged});

  final ValueChanged<bool>? onDrawerChanged;

  static const bone = Color(0xfff3eee7);
  static const mutedBone = Color(0xffb9aea5);
  static const graphite = Color(0xff2a1a10);
  static const ink = Color(0xff211712);

  @override
  State<HomeMenuScreen> createState() => _HomeMenuScreenState();
}

class _HomeMenuScreenState extends State<HomeMenuScreen>
    with RouteAware, WidgetsBindingObserver {
  static const bone = HomeMenuScreen.bone;
  String? _activeGameId;
  bool _checkingActiveGame = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkActiveGame();
    _showWelcomeIfPending();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkActiveGame();
  }

  /// The tour belongs to the first launch, so it opens over the menu
  /// rather than replacing it: skipping it leaves the player where they
  /// already were.
  Future<void> _showWelcomeIfPending() async {
    if (!await WelcomeScreen.isPending() || !mounted) return;
    await Navigator.push<void>(
        context,
        MaterialPageRoute(
            fullscreenDialog: true,
            builder: (route) =>
                WelcomeScreen(onDone: () => Navigator.pop(route))));
  }

  Future<void> _checkActiveGame() async {
    if (_checkingActiveGame || AppBackend.currentUser == null) return;
    _checkingActiveGame = true;
    try {
      final id = await GameRepository().findActiveGame();
      if (mounted) setState(() => _activeGameId = id);
    } catch (_) {
      // Keep the menu usable while offline; the next resume retries.
    } finally {
      _checkingActiveGame = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) appRouteObserver.subscribe(this, route);
  }

  @override
  void didPopNext() {
    if (mounted) {
      setState(() {});
      _checkActiveGame();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    appRouteObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppBackend.isConfigured) return _menu(context, null);
    return StreamBuilder<AuthState>(
      stream: AuthRepository().changes,
      initialData: AuthState(AuthChangeEvent.initialSession,
          AppBackend.client.auth.currentSession),
      builder: (context, snapshot) =>
          _menu(context, snapshot.data?.session?.user),
    );
  }

  Widget _menu(BuildContext context, User? user) => Scaffold(
        backgroundColor: const Color(0xff32180d),
        onDrawerChanged: widget.onDrawerChanged,
        drawer: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: MediaQuery.viewPaddingOf(context)),
            child: _drawer(context, user)),
        body: DecoratedBox(
          decoration: rokWood,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1)),
            child: SafeArea(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
                  child: _header(context),
                ),
                Expanded(
                  child: LayoutBuilder(builder: (context, box) {
                    // Everything fits above the bar on the phones people
                    // carry: the board takes what the cards leave over.
                    // Below that the page scrolls.
                    final playing = user != null && _activeGameId != null;
                    final compact = box.maxHeight < 560;
                    final gap = compact ? 8.0 : 10.0;
                    final ratings = compact ? 56.0 : 64.0;
                    final daily = compact ? 92.0 : 108.0;
                    final tiles = compact ? 60.0 : 104.0;
                    final assistant = compact ? 60.0 : 68.0;
                    final scene = (box.maxHeight -
                            (playing ? 72 + gap : 0) -
                            52 -
                            ratings -
                            daily -
                            tiles -
                            assistant -
                            gap * 6 -
                            8)
                        .clamp(72.0, 320.0);
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(children: [
                        SizedBox(
                            height: scene,
                            width: double.infinity,
                            child: BoardScene(game: _table)),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                          child: Column(children: [
                            if (playing) ...[
                              SizedBox(height: gap),
                              _ActiveGameCard(onTap: () async {
                                await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => OnlineGameScreen(
                                            gameId: _activeGameId!)));
                                _checkActiveGame();
                              }),
                            ],
                            SizedBox(height: gap),
                            BrassButton(
                                key: const ValueKey('online-play'),
                                icon: Icons.play_arrow_rounded,
                                label: 'Oyuna başla',
                                onTap: () => PlayModes.choose(context)),
                            SizedBox(height: gap),
                            SizedBox(
                                height: ratings,
                                child: _RatingsStrip(user: user)),
                            SizedBox(height: gap),
                            DailyPuzzleMenuEntry(
                                key: ValueKey('daily-${user?.id}'),
                                height: daily,
                                signedIn: user != null),
                            SizedBox(height: gap),
                            Row(children: [
                              Expanded(
                                child: _Tile(
                                    height: tiles,
                                    icon: Icons.extension_outlined,
                                    title: 'Bulmacalar',
                                    note: 'Seviyene göre taktik',
                                    onTap: () => _open(const PuzzleScreen())),
                              ),
                              SizedBox(width: gap),
                              Expanded(
                                child: _Tile(
                                    height: tiles,
                                    icon: Icons.bolt_outlined,
                                    title: 'Bulmaca Düellosu',
                                    note: 'Bire bir yarış',
                                    onTap: () =>
                                        _open(const PuzzleDuelScreen())),
                              ),
                            ]),
                            SizedBox(height: gap),
                            RokCard(
                              key: const ValueKey('assistant-play'),
                              accent: true,
                              height: assistant,
                              padding: EdgeInsets.zero,
                              onTap: () => PlayScreen.launchAssistant(context),
                              child: const IgnorePointer(
                                child: RokRow(
                                    icon: Icons.auto_awesome_outlined,
                                    title: 'Asistan',
                                    subtitle:
                                        'Hamlelerini stratejistinle planla',
                                    subtitleLines: 1),
                              ),
                            ),
                          ]),
                        ),
                      ]),
                    );
                  }),
                ),
              ]),
            ),
          ),
        ),
      );

  /// A few pieces left on the table, White to move.
  static final _table =
      c.Chess.fromFEN('3r2k1/5ppp/2n5/3Np3/8/2Q2N2/1P3PPP/3R2K1 w - - 0 1');

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  /// The panel behind the header's one button: who you are, and the
  /// screens that belong to an account rather than to a game.
  Widget _drawer(BuildContext context, User? user) {
    final username = user?.userMetadata?['username'] as String?;
    return Drawer(
      backgroundColor: const Color(0xff24150c),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(right: Radius.circular(24))),
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: rokWood,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RokCard(
                    child: Row(children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                            color: rokSurface2, shape: BoxShape.circle),
                        child: const Icon(Icons.person_outline_rounded,
                            color: rokBrass, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LText(username ?? 'Misafir',
                                  key: const ValueKey('drawer-name'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      RokText.heading.copyWith(fontSize: 18)),
                              LText(
                                  user == null
                                      ? 'Giriş yapmadın'
                                      : user.email ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: RokText.caption),
                            ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView(padding: EdgeInsets.zero, children: [
                      RokGroup(children: [
                        _DrawerLink(
                          icon: Icons.person_outline_rounded,
                          label: 'Profil',
                          onTap: () {
                            Navigator.pop(context);
                            _openProfile(context);
                          },
                        ),
                        // An account is what gives these three something to
                        // show: a subscription to hold, games already played,
                        // friends already made. Signed out they would each only
                        // lead to the login page, which the panel already offers
                        // at the bottom.
                        if (user != null) ...[
                          _DrawerLink(
                            key: const ValueKey('drawer-premium'),
                            icon: Icons.workspace_premium_rounded,
                            label: 'ROK Premium',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const SubscriptionScreen()));
                            },
                          ),
                          _DrawerLink(
                            key: const ValueKey('drawer-recent-games'),
                            icon: Icons.history_rounded,
                            label: 'Son Maçlar',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          const RecentGamesScreen()));
                            },
                          ),
                          _DrawerLink(
                            key: const ValueKey('drawer-friends'),
                            icon: Icons.people_outline_rounded,
                            label: 'Arkadaşlar',
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => const FriendsScreen()));
                            },
                          ),
                        ],
                        _DrawerLink(
                          key: const ValueKey('chess-leaderboard'),
                          icon: Icons.leaderboard_outlined,
                          label: 'Sıralama',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => SignInGate.rankings(
                                        const ChessLeaderboardScreen())));
                          },
                        ),
                        _DrawerLink(
                          key: const ValueKey('drawer-settings'),
                          icon: Icons.settings_outlined,
                          label: 'Ayarlar',
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const SettingsScreen()));
                          },
                        ),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  if (user == null)
                    BrassButton(
                        key: const ValueKey('login'),
                        label: 'Giriş yap',
                        onTap: () {
                          Navigator.pop(context);
                          _openAuth(context);
                        })
                  else
                    RokGroup(children: [
                      _DrawerLink(
                          key: const ValueKey('login'),
                          icon: Icons.logout_rounded,
                          label: 'Çıkış yap',
                          onTap: () {
                            Navigator.pop(context);
                            _showAccountActions(context);
                          }),
                    ]),
                ]),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Row(children: [
        const Icon(Icons.castle_rounded, color: bone, size: 26),
        const SizedBox(width: 10),
        const LText('ROK',
            maxLines: 1,
            style: TextStyle(
                color: bone,
                fontSize: 22,
                height: 1.2,
                fontWeight: FontWeight.w800,
                letterSpacing: 3.5)),
        const Spacer(),
        // The name, the profile and signing in and out used to crowd this
        // corner and still said little. One button now opens a panel where
        // each of them has room to be named.
        Builder(
          builder: (scaffoldContext) => Material(
            color: rokSurface,
            shape: const CircleBorder(side: BorderSide(color: rokBorder)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('menu-drawer'),
              onTap: () => Scaffold.of(scaffoldContext).openDrawer(),
              child: Tooltip(
                message: tr(context, 'Menü'),
                child: const SizedBox.square(
                    dimension: 42,
                    child: Icon(Icons.menu_rounded, color: bone, size: 22)),
              ),
            ),
          ),
        ),
      ]);

  Future<void> _showAccountActions(BuildContext context) async {
    final signOut = await showDialog<bool>(
      context: context,
      builder: (context) => RokDialog(
        title: const LText('Oturumu kapat'),
        content: const LText('ROK hesabından çıkmak istiyor musun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LText('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const LText('Çıkış yap'),
          ),
        ],
      ),
    );
    if (signOut != true) return;
    await AuthRepository().signOut();
    // The header reads `AppBackend.currentUser`, so it has to be rebuilt by
    // hand: nothing in the backend notifies listeners of an auth change.
    if (mounted) setState(() {});
  }

  /// Opens the sign-in screen and rebuilds the header afterwards, so the
  /// 'Giriş' label becomes 'Çıkış' the moment the user comes back.
  Future<void> _openAuth(BuildContext context) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openProfile(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
    if (mounted) setState(() {});
  }
}

class _RatingsStrip extends StatelessWidget {
  const _RatingsStrip({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    if (user == null) return _ratings(RatingSnapshot.initial);
    return FutureBuilder<RatingSnapshot>(
      future: GameRepository().loadRatings(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const RokCard(
              padding: EdgeInsets.zero,
              child: Center(
                  child: LText('Rating yüklenemedi', style: RokText.body)));
        }
        if (!snapshot.hasData) {
          return const RokCard(
              padding: EdgeInsets.zero,
              child: Center(
                  child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))));
        }
        return _ratings(snapshot.data!);
      },
    );
  }

  Widget _ratings(RatingSnapshot ratings) => RokCard(
        padding: EdgeInsets.zero,
        child: Row(children: [
          for (final (i, pool) in SpeedPool.values.indexed) ...[
            if (i > 0)
              const SizedBox(
                  height: 28,
                  child: VerticalDivider(width: 1, color: rokBorder)),
            Expanded(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('${ratings.ratingFor(pool)}',
                            style: RokText.number)),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: LText(pool.label,
                            maxLines: 1,
                            style: RokText.caption.copyWith(color: rokFaint))),
                  ]),
            ),
          ],
        ]),
      );
}

/// Half a line of the home page: a mark, a name and a few words.
class _Tile extends StatelessWidget {
  const _Tile(
      {required this.icon,
      required this.title,
      required this.note,
      required this.onTap,
      required this.height});

  final IconData icon;
  final String title, note;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final name = LText(title,
        maxLines: 2, overflow: TextOverflow.ellipsis, style: RokText.label);
    // On a short phone the mark and the name share one line.
    if (height < 90) {
      return RokCard(
        height: height,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          RokIconBox(icon, size: 34),
          const SizedBox(width: 10),
          Expanded(child: name),
        ]),
      );
    }
    return RokCard(
      height: height,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          RokIconBox(icon, size: 36),
          const Spacer(),
          const Icon(Icons.chevron_right_rounded, color: rokFaint, size: 22),
        ]),
        const Spacer(),
        FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: name),
        LText(note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RokText.caption),
      ]),
    );
  }
}

class _ActiveGameCard extends StatelessWidget {
  const _ActiveGameCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => RokCard(
        key: const ValueKey('resume-online-game'),
        accent: true,
        height: 72,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: const IgnorePointer(
          child: RokRow(
              icon: Icons.sync_rounded,
              title: 'Devam eden maç',
              subtitle: 'Tahtaya dön ve güncel konumdan devam et',
              subtitleLines: 1),
        ),
      );
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      RokRow(icon: icon, title: label, onTap: onTap);
}
