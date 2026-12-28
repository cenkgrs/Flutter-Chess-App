import 'dart:async';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_units.dart';

/// What the app needs from an ad network. Tests stand in for it.
abstract class AdNetwork {
  bool get supported;
  bool get offersRewards;

  /// Asks for consent where the law requires it and starts the SDK. Returns
  /// whether ads may be requested.
  Future<bool> prepare();
  Future<bool> privacyOptionsRequired();
  Future<void> showPrivacyOptions();

  void loadInterstitial();

  /// False when no ad was ready. Completes once the ad is closed.
  Future<bool> showInterstitial();

  /// True when the reward was earned, false when the player closed the ad
  /// early, null when there was no ad to show.
  Future<bool?> showRewarded();
}

class AdMobNetwork implements AdNetwork {
  InterstitialAd? _interstitial;
  DateTime? _loadedAt;
  bool _loading = false, _started = false;

  @override
  bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  bool get offersRewards => supported && AdUnits.rewarded.isNotEmpty;

  @override
  Future<bool> prepare() async {
    await _updateConsent();
    if (!await ConsentInformation.instance.canRequestAds()) return false;
    // Apple's question comes after the consent form, never on top of it. A
    // refusal is respected by the SDK and still leaves ads to show.
    if (await AppTrackingTransparency.trackingAuthorizationStatus ==
        TrackingStatus.notDetermined) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      await AppTrackingTransparency.requestTrackingAuthorization();
    }
    if (!_started) {
      _started = true;
      // The app is rated 4+, so its ads have to be as well.
      await MobileAds.instance.updateRequestConfiguration(
          RequestConfiguration(maxAdContentRating: MaxAdContentRating.g));
      await MobileAds.instance.initialize();
    }
    return true;
  }

  Future<void> _updateConsent() {
    final done = Completer<void>();
    void finish() {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
        (_) => finish());
    return done.future;
  }

  @override
  Future<bool> privacyOptionsRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  @override
  Future<void> showPrivacyOptions() async {
    // An ad fetched under the old answer must not outlive it.
    _interstitial?.dispose();
    _interstitial = null;
    await ConsentForm.showPrivacyOptionsForm((_) {});
  }

  @override
  void loadInterstitial() {
    final age =
        _loadedAt == null ? null : DateTime.now().difference(_loadedAt!);
    if (_interstitial != null && age! > const Duration(minutes: 55)) {
      _interstitial!.dispose();
      _interstitial = null;
    }
    if (_loading || _interstitial != null) return;
    _loading = true;
    unawaited(InterstitialAd.load(
        adUnitId: AdUnits.interstitial,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: (ad) {
          _loading = false;
          _interstitial = ad;
          _loadedAt = DateTime.now();
        }, onAdFailedToLoad: (_) {
          _loading = false;
        })).catchError((_) {
      _loading = false;
    }));
  }

  @override
  Future<bool> showInterstitial() async {
    final ad = _interstitial;
    if (ad == null) return false; // Never make the player wait for a load.
    _interstitial = null;
    final closed = Completer<bool>();
    void finish(bool shown) {
      ad.dispose();
      if (!closed.isCompleted) closed.complete(shown);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(true),
      onAdFailedToShowFullScreenContent: (_, __) => finish(false),
    );
    await ad.show();
    return closed.future;
  }

  @override
  Future<bool?> showRewarded() async {
    final loaded = Completer<RewardedAd?>();
    unawaited(RewardedAd.load(
        adUnitId: AdUnits.rewarded,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) {
          // Too late: the player has been told there is no ad.
          loaded.isCompleted ? ad.dispose() : loaded.complete(ad);
        }, onAdFailedToLoad: (_) {
          if (!loaded.isCompleted) loaded.complete(null);
        })).catchError((_) {
      if (!loaded.isCompleted) loaded.complete(null);
    }));
    Timer(const Duration(seconds: 12), () {
      if (!loaded.isCompleted) loaded.complete(null);
    });
    final ad = await loaded.future;
    if (ad == null) return null;

    var earned = false;
    final closed = Completer<bool?>();
    void finish(bool? result) {
      ad.dispose();
      if (!closed.isCompleted) closed.complete(result);
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(earned),
      onAdFailedToShowFullScreenContent: (_, __) => finish(null),
    );
    await ad.show(onUserEarnedReward: (_, __) => earned = true);
    return closed.future;
  }
}
