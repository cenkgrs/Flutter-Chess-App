import 'package:chess_puzzle_app/ads/ad_network.dart';
import 'package:chess_puzzle_app/ads/ad_rules.dart';
import 'package:chess_puzzle_app/ads/ads.dart';
import 'package:chess_puzzle_app/backend/feature_limits.dart';
import 'package:chess_puzzle_app/widgets/daily_limit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNetwork implements AdNetwork {
  int prepared = 0, shown = 0, loads = 0;
  bool ready = false, canRequest = true;
  bool? reward = true;

  @override
  bool supported = true;
  @override
  bool offersRewards = true;
  @override
  Future<bool> prepare() async {
    prepared++;
    return canRequest;
  }

  @override
  Future<bool> privacyOptionsRequired() async => true;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  void loadInterstitial() {
    loads++;
    ready = true;
  }

  @override
  Future<bool> showInterstitial() async {
    if (!ready) return false;
    ready = false;
    shown++;
    return true;
  }

  @override
  Future<bool?> showRewarded() async => reward;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeNetwork network;
  late DateTime now;

  Ads build({bool premium = false, Object? settings}) => Ads(
      network: network,
      premium: () async => premium,
      settings: () async => settings,
      clock: () => now);

  Future<void> play(Ads ads) async {
    await ads.gameFinished();
    await ads.betweenGames();
    await pumpEventQueue();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    network = FakeNetwork();
    now = DateTime(2026, 12, 28, 12);
  });

  test('the first two games are free, and nothing is asked before them',
      () async {
    final ads = build();
    await ads.start();
    await play(ads);
    expect(network.prepared, 0);
    await play(ads);
    expect(network.shown, 0);
    expect(network.prepared, 1, reason: 'consent is settled at the menu');
    await play(ads);
    expect(network.shown, 1);
  });

  test('three minutes pass between ads', () async {
    final ads = build();
    for (var i = 0; i < 3; i++) {
      await play(ads);
    }
    now = now.add(const Duration(minutes: 2, seconds: 59));
    await play(ads);
    expect(network.shown, 1);
    now = now.add(const Duration(seconds: 1));
    await play(ads);
    expect(network.shown, 2);
  });

  test('an ad watched for a reward counts toward the wait', () async {
    final ads = build();
    for (var i = 0; i < 3; i++) {
      await play(ads);
    }
    now = now.add(const Duration(minutes: 10));
    expect(await ads.watchForReward('game_analysis'), isTrue);
    await play(ads);
    expect(network.shown, 1);
  });

  test('a subscriber sees no ad and is asked for no consent', () async {
    final ads = build(premium: true);
    for (var i = 0; i < 6; i++) {
      await play(ads);
    }
    await ads.start();
    expect(network.shown, 0);
    expect(network.prepared, 0);
  });

  test('without consent no ad is requested', () async {
    network.canRequest = false;
    final ads = build();
    for (var i = 0; i < 5; i++) {
      await play(ads);
    }
    expect(network.loads, 0);
    expect(await ads.watchForReward('game_analysis'), isNull);
  });

  test('the server can space ads out or turn them off', () async {
    var ads = build(settings: {'interval_seconds': 300});
    for (var i = 0; i < 3; i++) {
      await play(ads);
    }
    now = now.add(const Duration(minutes: 4));
    await play(ads);
    expect(network.shown, 1);

    SharedPreferences.setMockInitialValues({'ad_games_finished': 50});
    network = FakeNetwork();
    ads = build(settings: {'enabled': false});
    await ads.start();
    await play(ads);
    expect(network.shown, 0);
    expect(network.loads, 0);
  });

  test('settings that make no sense fall back or are bounded', () {
    expect(AdRules.fromJson('x').interval, const Duration(minutes: 3));
    expect(AdRules.fromJson({'interval_seconds': 0}).interval,
        const Duration(minutes: 1));
    expect(AdRules.fromJson({'enabled': 'no'}).enabled, isTrue);
  });

  group('a spent allowance', () {
    late DailyFeatureLimits limits;
    late Ads previous;
    setUp(() {
      previous = Ads.instance;
    });
    tearDown(() => Ads.instance = previous);

    Future<({Future<bool> value})> ask(WidgetTester tester) async {
      Ads.instance = build();
      // Made here, not in setUp: its first future has to belong to the test's
      // own clock, or awaiting it never returns.
      limits = DailyFeatureLimits(
          signedIn: () => false, premium: () async => false, now: () => now);
      await limits.claim(DailyFeature.gameAnalysis);
      late BuildContext context;
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: Builder(
          builder: (c) {
        context = c;
        return const SizedBox();
      }))));
      final answer = claimDailyFeature(context, DailyFeature.gameAnalysis,
          limits: limits);
      await tester.pumpAndSettle();
      // Wrapped, or returning it from here would wait for it.
      return (value: answer);
    }

    testWidgets('an ad buys exactly one more use', (tester) async {
      final answer = await ask(tester);
      await tester.tap(find.byKey(const ValueKey('watch-ad')));
      await tester.pumpAndSettle();
      expect(await answer.value, isTrue);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect((await limits.claim(DailyFeature.gameAnalysis)).allowed, isFalse);
    });

    testWidgets('closing the ad early earns nothing', (tester) async {
      network.reward = false;
      final answer = await ask(tester);
      await tester.tap(find.byKey(const ValueKey('watch-ad')));
      await tester.pumpAndSettle();
      expect(await answer.value, isFalse);
      expect((await limits.claim(DailyFeature.gameAnalysis)).allowed, isFalse);
    });

    testWidgets('no ad to show is said so', (tester) async {
      network.reward = null;
      final answer = await ask(tester);
      await tester.tap(find.byKey(const ValueKey('watch-ad')));
      await tester.pumpAndSettle();
      expect(await answer.value, isFalse);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('without a rewarded unit only the subscription is offered',
        (tester) async {
      network.offersRewards = false;
      final answer = await ask(tester);
      expect(find.byKey(const ValueKey('watch-ad')), findsNothing);
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
      expect(await answer.value, isFalse);
    });
  });

  test('a use earned for the assistant is not spent on analysis', () async {
    final limits = DailyFeatureLimits(
        signedIn: () => true,
        premium: () async => false,
        now: () => now,
        request: (name, params) async =>
            {'allowed': false, 'used': 1, 'limit': 1, 'remaining': 0});
    await limits.grant(DailyFeature.assistantGame);
    expect((await limits.claim(DailyFeature.gameAnalysis)).allowed, isFalse);
    expect((await limits.status())[DailyFeature.assistantGame]!.allowed, isTrue);
    expect((await limits.claim(DailyFeature.assistantGame)).allowed, isTrue);
    expect((await limits.claim(DailyFeature.assistantGame)).allowed, isFalse);
  });
}
