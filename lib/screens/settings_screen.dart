import '../widgets/rok_kit.dart';
import '../ads/ads.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../audio/game_sounds.dart';
import '../backend/puzzle_reminder.dart';
import '../l10n/app_language.dart';
import '../theme/board_theme.dart';
import '../widgets/settings_rows.dart';
import 'board_theme_screen.dart';

/// Everything the player sets rather than is.
///
/// These choices used to sit in the profile page, below the player's own
/// record, which made one page answer two questions: who am I here, and
/// how do I want the app to behave. The profile keeps the first.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.openLink});

  /// Injected so a test can watch a link without opening a browser.
  final Future<bool> Function(Uri uri)? openLink;

  static final privacyUri =
      Uri.parse('https://cenkgrs.github.io/rok-site/privacy.html');
  static final supportUri =
      Uri.parse('https://cenkgrs.github.io/rok-site/support.html');

  Future<void> _openLink(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final opened = await (openLink?.call(uri) ??
          launchUrl(uri, mode: LaunchMode.externalApplication));
      if (!opened) _failed(messenger);
    } catch (_) {
      _failed(messenger);
    }
  }

  void _failed(ScaffoldMessengerState messenger) => messenger.showSnackBar(
        const SnackBar(content: LText('Bağlantı açılamadı. Tekrar dene.')),
      );

  void _chooseLanguage(BuildContext context) => showDialog<void>(
      context: context,
      builder: (dialog) => RokWoodDialog(
          title: const LText('Dil'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final option in <String?, String>{
              null: 'Cihaz dili',
              'tr': 'Türkçe',
              'en': 'English',
              'de': 'Deutsch',
              'ru': 'Русский'
            }.entries)
              ListTile(
                  title: LText(option.value),
                  trailing:
                      AppLanguage.instance.locale?.languageCode == option.key
                          ? const Icon(Icons.check)
                          : null,
                  onTap: () {
                    AppLanguage.instance.set(option.key);
                    Navigator.pop(dialog);
                  }),
          ])));

  @override
  Widget build(BuildContext context) => RokScaffold(
        appBar: AppBar(title: const LText('Ayarlar')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              RokGroup(title: 'Uygulama', children: [
                ListenableBuilder(
                    listenable: AppLanguage.instance,
                    builder: (context, _) => SettingsLink(
                          key: const ValueKey('language-link'),
                          icon: Icons.language,
                          title: 'Dil',
                          subtitle: AppLanguage.instance.locale?.languageCode
                                  .toUpperCase() ??
                              'Cihaz dili',
                          onTap: () => _chooseLanguage(context),
                        )),
                ListenableBuilder(
                    listenable: BoardTheme.instance,
                    builder: (context, _) => SettingsLink(
                          key: const ValueKey('board-theme-link'),
                          icon: Icons.grid_view_rounded,
                          title: 'Tahta görünümü',
                          subtitle:
                              '${tr(context, boardSkin.label)} · ${tr(context, boardPieces.label)}',
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const BoardThemeScreen())),
                        )),
                ListenableBuilder(
                    listenable: GameSounds.instance,
                    builder: (context, _) => SettingsSwitch(
                          key: const ValueKey('sound-effects-toggle'),
                          icon: GameSounds.instance.enabled
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          title: 'Ses efektleri',
                          subtitle: 'Hamle, oyun başlangıcı ve zafer sesleri',
                          value: GameSounds.instance.enabled,
                          onChanged: GameSounds.instance.setEnabled,
                        )),
                ListenableBuilder(
                    listenable: PuzzleReminder.instance,
                    builder: (context, _) => SettingsSwitch(
                          key: const ValueKey('puzzle-reminder-toggle'),
                          icon: PuzzleReminder.instance.enabled
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_off_rounded,
                          title: 'Bulmaca hatırlatıcısı',
                          subtitle:
                              'Günün bulmacası çözülmediyse akşam haber ver',
                          value: PuzzleReminder.instance.enabled,
                          onChanged: (on) async {
                            await PuzzleReminder.instance.markAsked();
                            await PuzzleReminder.instance.setEnabled(on);
                          },
                        )),
              ]),
              const SizedBox(height: 18),
              ValueListenableBuilder<bool>(
                  valueListenable: Ads.instance.privacyRequired,
                  builder: (_, required, __) =>
                      RokGroup(title: 'Hakkında', children: [
                        if (required)
                          SettingsLink(
                              icon: Icons.privacy_tip_outlined,
                              title: 'Reklam gizlilik tercihleri',
                              subtitle: 'İzinlerini yönet',
                              onTap: Ads.instance.privacyOptions),
                        SettingsLink(
                          key: const ValueKey('privacy-policy-link'),
                          icon: Icons.policy_outlined,
                          title: 'Gizlilik Politikası',
                          subtitle: 'Verilerinin nasıl işlendiğini incele',
                          onTap: () => _openLink(context, privacyUri),
                        ),
                        SettingsLink(
                          key: const ValueKey('support-link'),
                          icon: Icons.support_agent_outlined,
                          title: 'Destek',
                          subtitle: 'Yardım ve iletişim seçenekleri',
                          onTap: () => _openLink(context, supportUri),
                        ),
                      ])),
              const SizedBox(height: 12),
              // The licences of the engine and the libraries ask for their
              // text to come with the app. Nothing more is owed than that.
              Center(
                child: TextButton(
                    key: const ValueKey('licences-link'),
                    style: TextButton.styleFrom(foregroundColor: rokFaint),
                    onPressed: () => showLicensePage(
                        context: context, applicationName: 'ROK'),
                    child: const LText('Lisanslar',
                        style: TextStyle(fontSize: 13))),
              ),
            ],
          ),
        ),
      );
}
