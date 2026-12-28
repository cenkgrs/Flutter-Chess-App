/// When an ad may appear between games. The numbers can be changed from the
/// server (`app_settings`, key `ads`) without a release.
class AdRules {
  const AdRules({
    this.enabled = true,
    this.interval = const Duration(minutes: 3),
    this.freeGames = 2,
  });

  /// Turns off ads between games. Ads the player asks for are not affected.
  final bool enabled;

  /// The least time between the end of one ad and the start of the next.
  final Duration interval;

  /// Games a new player finishes before the first ad.
  final int freeGames;

  static AdRules fromJson(Object? json) {
    const fallback = AdRules();
    if (json is! Map) return fallback;
    final seconds = json['interval_seconds'], games = json['free_games'];
    return AdRules(
      enabled:
          json['enabled'] is bool ? json['enabled'] as bool : fallback.enabled,
      // Never below a minute, so a typo on the server cannot put an ad after
      // every ten-move game.
      interval: seconds is num
          ? Duration(seconds: seconds.toInt().clamp(60, 86400))
          : fallback.interval,
      freeGames:
          games is num ? games.toInt().clamp(0, 1000) : fallback.freeGames,
    );
  }

  bool allows(
      {required int gamesFinished,
      required DateTime now,
      required DateTime? lastAd}) {
    if (!enabled || gamesFinished <= freeGames) return false;
    if (lastAd == null) return true;
    final since = now.difference(lastAd);
    // A clock set backwards would otherwise silence ads until it catches up.
    return since.isNegative || since >= interval;
  }
}
