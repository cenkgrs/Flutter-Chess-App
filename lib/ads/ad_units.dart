import 'package:flutter/foundation.dart';

/// The AdMob units. These ids are public: they are readable in any copy of
/// the app. The matching application id is in ios/Runner/Info.plist.
abstract final class AdUnits {
  static const interstitialUnit = 'ca-app-pub-3602909305932991/3343520571';

  /// tools/build_release.sh refuses to build without this, and with it empty
  /// the app hides the offer.
  static const rewardedUnit = 'ca-app-pub-3602909305932991/2424815212';

  // Google's own test units. Tapping a live ad on a developer's phone can get
  // an AdMob account closed, so only a release build asks for live ones.
  static const _testInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const _testRewarded = 'ca-app-pub-3940256099942544/1712485313';

  static String get interstitial =>
      kReleaseMode ? interstitialUnit : _testInterstitial;
  static String get rewarded => kReleaseMode ? rewardedUnit : _testRewarded;
}
