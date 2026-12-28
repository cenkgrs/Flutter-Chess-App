import 'dart:async';

import '../ads/ads.dart';
import '../screens/subscription_screen.dart';
import '../backend/subscriptions.dart';
import 'package:flutter/material.dart';

import '../backend/feature_limits.dart';
import '../l10n/app_language.dart';
import 'rok_style.dart';

/// Spends one of today's free uses of [feature] and returns whether the
/// caller may go ahead, explaining the refusal to the player if not.
///
Future<bool> claimDailyFeature(
  BuildContext context,
  DailyFeature feature, {
  DailyFeatureLimits? limits,
}) async {
  final counter = limits ?? DailyFeatureLimits.instance;
  final allowance = await counter.claim(feature);
  if (allowance.allowed) return true;
  if (!context.mounted) return false;

  if (!await _offerMore(context, feature, allowance, counter)) return false;
  // What was just earned or bought still has to be spent.
  return (await counter.claim(feature)).allowed;
}

/// Check entry without consuming the allowance. The first assistant question
/// still spends it, so opening and leaving the board remains free.
Future<bool> checkDailyFeature(BuildContext context, DailyFeature feature,
    {DailyFeatureLimits? limits}) async {
  final counter = limits ?? DailyFeatureLimits.instance;
  final status = await counter.status();
  if (!context.mounted) return false;
  final allowance = status[feature];
  if (allowance == null || allowance.allowed) return true;
  return _offerMore(context, feature, allowance, counter);
}

enum _Choice { ad, subscribe }

/// Returns whether the player now has another use, by an ad or a subscription.
Future<bool> _offerMore(BuildContext context, DailyFeature feature,
    FeatureAllowance allowance, DailyFeatureLimits counter) async {
  final rewards = Ads.instance.offersRewards;
  final choice = await showDialog<_Choice>(
    context: context,
    builder: (dialog) => RokDialog(
      icon: const Icon(Icons.hourglass_bottom_rounded),
      title: LText(switch (feature) {
        DailyFeature.assistantGame => 'Bugünlük asistan hakkın doldu',
        DailyFeature.gameAnalysis => 'Bugünlük analiz hakkın doldu',
      }),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        LText(
            switch (feature) {
              DailyFeature.assistantGame =>
                'Bugünlük ücretsiz asistanlı maç hakkını kullandın. Abonelikle sınırsız asistanlı maç oynayabilirsin.',
              DailyFeature.gameAnalysis =>
                'Bugünlük ücretsiz analiz hakkını kullandın. Abonelikle sınırsız maç analizi yapabilirsin.',
            },
            textAlign: TextAlign.center),
        const SizedBox(height: 10),
        LText(_resetLine(allowance.resetsAt),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xffb9aea5), fontSize: 14)),
      ]),
      actions: [
        // One column of equal buttons. Loose in `actions` they are sized to
        // their own labels and end up as a staircase.
        Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rewards) ...[
                FilledButton.icon(
                    key: const ValueKey('watch-ad'),
                    onPressed: () => Navigator.pop(dialog, _Choice.ad),
                    icon: const Icon(Icons.play_circle_outline_rounded),
                    label: const LText('Reklam izle, bir hak kazan')),
                const SizedBox(height: 8),
                OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: rokBone,
                        minimumSize: const Size(48, 48),
                        side: const BorderSide(color: Color(0xff8b7966)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8))),
                    onPressed: () => Navigator.pop(dialog, _Choice.subscribe),
                    child: const LText('Abonelik seçenekleri')),
              ] else
                FilledButton(
                    onPressed: () => Navigator.pop(dialog, _Choice.subscribe),
                    child: const LText('Abonelik seçenekleri')),
              TextButton(
                  onPressed: () => Navigator.pop(dialog),
                  child: const LText('Tamam')),
            ]),
      ],
    ),
  );
  if (choice == _Choice.ad && context.mounted) {
    return _watchAd(context, feature, counter);
  }
  if (choice == _Choice.subscribe && context.mounted) {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const SubscriptionScreen()));
    return SubscriptionStore.instance.refresh();
  }
  return false;
}

Future<bool> _watchAd(BuildContext context, DailyFeature feature,
    DailyFeatureLimits counter) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.maybeOf(context);
  // Fetching an ad takes a few seconds on a slow connection.
  final waiting = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const PopScope(
          canPop: false, child: Center(child: CircularProgressIndicator())));
  unawaited(navigator.push(waiting));
  final earned = await Ads.instance.watchForReward(feature.key);
  if (waiting.isActive) navigator.removeRoute(waiting);
  if (earned == null) {
    messenger?.showSnackBar(const SnackBar(
        content:
            LText('Şu an gösterilecek reklam yok. Biraz sonra tekrar dene.')));
  }
  if (earned != true) return false;
  await counter.grant(feature);
  return true;
}

String _resetLine(DateTime? resetsAt) {
  if (resetsAt == null) return 'Hakkın gece yarısı yenilenir.';
  final minutes = resetsAt.difference(DateTime.now()).inMinutes;
  if (minutes < 60) return 'Hakkın birazdan yenilenir.';
  // Rounded up: the allowance returns at a fixed moment, so reporting the
  // whole hours already elapsed would name a time that has not arrived.
  return 'Hakkın ${(minutes / 60).ceil()} saat sonra yenilenir.';
}
