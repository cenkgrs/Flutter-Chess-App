import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../backend/analytics.dart';
import '../backend/app_backend.dart';
import '../backend/subscriptions.dart';
import 'ad_network.dart';
import 'ad_rules.dart';

/// Every ad in the app goes through here.
///
/// Between games against the computer one may appear by itself, under
/// [AdRules]. Rated online play has none, and neither does the middle of any
/// game. The other kind the player asks for, to use the assistant or the
/// analysis once more. A subscriber sees neither, and is never asked for
/// consent or tracking. Nothing here may stop a game: every failure means no
/// ad.
class Ads {
  Ads({
    AdNetwork? network,
    Future<bool> Function()? premium,
    Future<Object?> Function()? settings,
    DateTime Function()? clock,
  })  : _network = network ?? AdMobNetwork(),
        _premium = premium ?? SubscriptionStore.instance.refresh,
        _settings = settings ?? _serverSettings,
        _now = clock ?? DateTime.now;

  static Ads instance = Ads();

  static const _gamesKey = 'ad_games_finished';
  static const _lastKey = 'ad_last_shown';

  final AdNetwork _network;
  final Future<bool> Function() _premium;
  final Future<Object?> Function() _settings;
  final DateTime Function() _now;

  /// Whether the player must be able to reopen the consent form.
  final privacyRequired = ValueNotifier(false);

  AdRules _rules = const AdRules();
  Future<bool>? _preparing;
  bool _showing = false;

  static Future<Object?> _serverSettings() async {
    if (!AppBackend.isConfigured) return null;
    final row = await AppBackend.client
        .from('app_settings')
        .select('value')
        .eq('key', 'ads')
        .maybeSingle();
    return row?['value'];
  }

  /// At launch. A player still in the first few games is asked nothing yet.
  Future<void> start() async {
    if (!_network.supported) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if ((prefs.getInt(_gamesKey) ?? 0) < _rules.freeGames) return;
      if (await _premium()) return;
      if (await _prepare() && _rules.enabled) _network.loadInterstitial();
    } catch (_) {}
  }

  /// Prepares once. A failed attempt is forgotten, so the next moment that
  /// needs an ad tries again.
  Future<bool> _prepare() async {
    final running = _preparing ??= _prepareOnce();
    final ready = await running;
    if (!ready) _preparing = null;
    return ready;
  }

  Future<bool> _prepareOnce() async {
    try {
      _rules = AdRules.fromJson(
          await _settings().timeout(const Duration(seconds: 5)));
    } catch (_) {}
    try {
      final ready = await _network.prepare();
      privacyRequired.value = await _network.privacyOptionsRequired();
      return ready;
    } catch (_) {
      return false;
    }
  }

  /// Why an ad did or did not appear, for a phone being tested.
  static void _note(String text) {
    if (!kReleaseMode) debugPrint('ROK_ADS $text');
  }

  Future<void> gameFinished() async {
    if (!_network.supported) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_gamesKey, (prefs.getInt(_gamesKey) ?? 0) + 1);
    } catch (_) {}
  }

  /// Call when the player leaves a finished game against the computer, and
  /// wait for it before moving on: it completes when the ad is closed.
  Future<void> betweenGames() async {
    if (!_network.supported || _showing) return;
    _showing = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final games = prefs.getInt(_gamesKey) ?? 0;
      if (games < _rules.freeGames) {
        return _note('no ad: game $games of ${_rules.freeGames} free');
      }
      if (await _premium()) return _note('no ad: Premium');
      final last = prefs.getInt(_lastKey);
      final allowed = _rules.allows(
          gamesFinished: games,
          now: _now(),
          lastAd:
              last == null ? null : DateTime.fromMillisecondsSinceEpoch(last));
      final shown = allowed && await _network.showInterstitial();
      _note(shown
          ? 'ad shown after game $games'
          : allowed
              ? 'no ad: none loaded yet'
              : 'no ad: too soon or still a free game (game $games)');
      if (shown) {
        await prefs.setInt(_lastKey, _now().millisecondsSinceEpoch);
        AnalyticsService.instance
            .log(AnalyticsEvent.adShown, metadata: {'kind': 'interstitial'});
      }
      // Not awaited: the next ad is fetched while the player plays on.
      unawaited(_prepare().then((ready) {
        if (ready && _rules.enabled) _network.loadInterstitial();
      }));
    } catch (_) {
    } finally {
      _showing = false;
    }
  }

  bool get offersRewards => _network.offersRewards;

  /// An ad the player chose to watch. True when it earned [reason], false when
  /// it was closed early, null when there was none to show.
  Future<bool?> watchForReward(String reason) async {
    if (!offersRewards || _showing) return null;
    _showing = true;
    try {
      if (!await _prepare()) return null;
      final earned = await _network.showRewarded();
      if (earned == null) return null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastKey, _now().millisecondsSinceEpoch);
      AnalyticsService.instance
          .log(AnalyticsEvent.adShown, metadata: {'kind': 'rewarded'});
      if (earned) {
        AnalyticsService.instance
            .log(AnalyticsEvent.adReward, metadata: {'feature': reason});
      }
      return earned;
    } catch (_) {
      return null;
    } finally {
      _showing = false;
    }
  }

  Future<void> privacyOptions() async {
    try {
      await _network.showPrivacyOptions();
    } catch (_) {}
  }
}
