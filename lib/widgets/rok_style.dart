import '../l10n/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const rokBrass = Color(0xffd9b77e);
const rokHairline = Color(0x24f3eee7);
const rokBone = Color(0xfff3eee7);
const rokInk = Color(0xff211712);

/// What a card is cut from, and the darker inset used inside one.
const rokSurface = Color(0xff321f13);
const rokSurface2 = Color(0xff45301f);
const rokBorder = Color(0xff4f3a2a);

/// Text that explains, and text that only labels.
const rokMuted = Color(0xffcbbfb3);
const rokFaint = Color(0xff9d8f82);

const rokFont = 'Manrope';
const rokTabular = [FontFeature.tabularFigures()];

/// The type scale every page is set in.
abstract final class RokText {
  static const title = TextStyle(
      color: rokBone,
      fontSize: 24,
      height: 30 / 24,
      letterSpacing: -.5,
      fontWeight: FontWeight.w700);
  static const heading = TextStyle(
      color: rokBone,
      fontSize: 17,
      height: 22 / 17,
      letterSpacing: -.2,
      fontWeight: FontWeight.w700);
  static const label = TextStyle(
      color: rokBone,
      fontSize: 15,
      height: 20 / 15,
      letterSpacing: -.1,
      fontWeight: FontWeight.w600);
  static const body = TextStyle(
      color: rokMuted,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500);
  static const caption = TextStyle(
      color: rokMuted,
      fontSize: 12.5,
      height: 16 / 12.5,
      fontWeight: FontWeight.w500);
  static const overline = TextStyle(
      color: rokFaint,
      fontSize: 11,
      height: 14 / 11,
      letterSpacing: 1.2,
      fontWeight: FontWeight.w700);
  static const number = TextStyle(
      color: rokBone,
      fontSize: 20,
      height: 24 / 20,
      letterSpacing: -.3,
      fontWeight: FontWeight.w700,
      fontFeatures: rokTabular);
}

/// The dark wood panels and sheets are cut from.
const rokGraphite = Color(0xff2a1a10);

/// Match results use a dedicated, full-width action layout, not a generic alert.
/// The way from a finished game into its analysis. It is the one gold button
/// on a result dialog: as a plain line of text between two others it was
/// passed over after every one of seventy games.
class ShowMistakesButton extends StatelessWidget {
  const ShowMistakesButton({super.key, required this.onPressed});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
      style: FilledButton.styleFrom(
          backgroundColor: const Color(0xffd9b77e),
          foregroundColor: const Color(0xff241a12)),
      onPressed: onPressed,
      icon: const Icon(Icons.insights_rounded),
      label: const LText('Hatalarımı göster'));
}

class RokResultDialog extends StatelessWidget {
  const RokResultDialog(
      {super.key,
      this.icon,
      required this.title,
      this.content,
      required this.actions});
  final Widget? icon, content;
  final Widget title;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: rokSurface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: rokBorder)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
          child: Theme(
            data: rokTheme().copyWith(
              textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                      foregroundColor: rokMuted,
                      minimumSize: const Size.fromHeight(46))),
              // A second choice stands back from the brass one above it.
              filledButtonTheme: FilledButtonThemeData(
                  style: FilledButton.styleFrom(
                      backgroundColor: rokSurface2,
                      foregroundColor: rokBone,
                      minimumSize: const Size.fromHeight(50),
                      textStyle: const TextStyle(
                          fontFamily: rokFont,
                          fontSize: 15,
                          fontWeight: FontWeight.w700),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)))),
            ),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                          color: rokSurface2, shape: BoxShape.circle),
                      child: IconTheme(
                          data: const IconThemeData(color: rokBrass, size: 30),
                          child: icon ?? const Icon(Icons.flag_outlined)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const LText('OYUN TAMAMLANDI',
                      textAlign: TextAlign.center, style: RokText.overline),
                  const SizedBox(height: 6),
                  DefaultTextStyle(
                      style: RokText.title.copyWith(fontSize: 28, height: 1.2),
                      textAlign: TextAlign.center,
                      child: title),
                  if (content != null) ...[
                    const SizedBox(height: 8),
                    DefaultTextStyle(
                        style: RokText.body,
                        textAlign: TextAlign.center,
                        child: content!),
                  ],
                  const SizedBox(height: 20),
                  ...actions.map((action) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: action)),
                ]),
          ),
        ),
      );
}

class RokDialog extends StatelessWidget {
  const RokDialog(
      {super.key, this.icon, this.title, this.content, this.actions});
  final Widget? icon, title, content;
  final List<Widget>? actions;
  @override
  Widget build(BuildContext context) => Theme(
      data: rokTheme(),
      child: AlertDialog(
        scrollable: true,
        clipBehavior: Clip.antiAlias,
        icon: Center(
          child: Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: rokSurface2),
              child: IconTheme(
                  data: const IconThemeData(color: rokBrass, size: 30),
                  child: icon ?? const Icon(Icons.castle_outlined))),
        ),
        title: title,
        content: content,
        actions: actions,
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      ));
}

class RokWoodDialog extends StatelessWidget {
  const RokWoodDialog(
      {super.key,
      required this.title,
      required this.content,
      this.actions = const []});
  final Widget title, content;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: rokSurface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: rokBorder)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Theme(
              data: rokTheme(),
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DefaultTextStyle(style: RokText.title, child: title),
                    const SizedBox(height: 12),
                    DefaultTextStyle(
                        style: RokText.body.copyWith(height: 1.45),
                        child: content),
                    const SizedBox(height: 16),
                    ...actions,
                  ])),
        ),
      );
}

const rokWood = BoxDecoration(
    color: Color(0xff24150c),
    image: DecorationImage(
        image: AssetImage('lib/images/wood/background.png'),
        fit: BoxFit.cover,
        colorFilter: ColorFilter.mode(Color(0x8c120a05), BlendMode.srcOver)));

/// What a page is written in: bone on walnut, with brass for what can be
/// pressed. Pages set only what they do differently.
ThemeData rokTheme() {
  final edge = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const field = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: rokBorder));
  const button =
      TextStyle(fontFamily: rokFont, fontSize: 15, fontWeight: FontWeight.w700);
  return ThemeData(
    useMaterial3: true,
    fontFamily: rokFont,
    colorScheme: const ColorScheme.dark(
        primary: rokBrass,
        onPrimary: rokInk,
        surface: rokSurface,
        onSurface: rokBone,
        onSurfaceVariant: rokMuted,
        outline: Color(0xff6b5644),
        outlineVariant: rokBorder,
        secondary: rokMuted,
        secondaryContainer: rokSurface2,
        onSecondaryContainer: rokBone,
        error: Color(0xffffb4ab)),
    scaffoldBackgroundColor: const Color(0xff24150c),
    appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: rokBone,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
            fontFamily: rokFont,
            color: rokBone,
            fontSize: 20,
            letterSpacing: -.3,
            fontWeight: FontWeight.w700)),
    cardTheme: CardThemeData(
        color: rokSurface,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: rokBorder))),
    dividerTheme: const DividerThemeData(color: rokBorder, thickness: 1),
    listTileTheme:
        const ListTileThemeData(textColor: rokBone, iconColor: rokBrass),
    iconTheme: const IconThemeData(color: rokBone),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xff231409),
        labelStyle: const TextStyle(color: rokMuted),
        hintStyle: const TextStyle(color: rokFaint),
        floatingLabelStyle: const TextStyle(color: rokBrass),
        prefixIconColor: rokMuted,
        suffixIconColor: rokMuted,
        counterStyle: const TextStyle(color: rokFaint),
        border: field,
        enabledBorder: field,
        focusedBorder: field.copyWith(
            borderSide: const BorderSide(color: rokBrass, width: 1.4))),
    chipTheme: ChipThemeData(
        backgroundColor: rokSurface,
        selectedColor: rokBrass,
        showCheckmark: false,
        side: const BorderSide(color: rokBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: const TextStyle(
            fontFamily: rokFont, color: rokBone, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(
            fontFamily: rokFont, color: rokInk, fontWeight: FontWeight.w700)),
    segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
            backgroundColor: rokSurface,
            foregroundColor: rokBone,
            selectedForegroundColor: rokInk,
            selectedBackgroundColor: rokBrass,
            side: const BorderSide(color: rokBorder),
            textStyle: button.copyWith(fontSize: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)))),
    switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? rokInk : rokMuted),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? rokBrass : rokSurface2),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? rokBrass
                : const Color(0xff6b5644))),
    checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? rokBrass : null),
        checkColor: const WidgetStatePropertyAll(rokInk),
        side: const BorderSide(color: rokMuted, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5))),
    dialogTheme: DialogThemeData(
        backgroundColor: rokSurface,
        surfaceTintColor: Colors.transparent,
        iconColor: rokBone,
        titleTextStyle: const TextStyle(
            fontFamily: rokFont,
            color: rokBone,
            fontSize: 20,
            letterSpacing: -.3,
            fontWeight: FontWeight.w700),
        contentTextStyle: const TextStyle(
            fontFamily: rokFont,
            color: rokMuted,
            fontSize: 14.5,
            height: 1.45,
            fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: rokBorder))),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: rokBrass,
            foregroundColor: rokInk,
            disabledBackgroundColor: const Color(0x33d9b77e),
            disabledForegroundColor: const Color(0x99f3eee7),
            minimumSize: const Size(48, 50),
            textStyle: button,
            shape: edge)),
    outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
            foregroundColor: rokBone,
            minimumSize: const Size(48, 50),
            side: const BorderSide(color: Color(0xff6b5644)),
            textStyle: button,
            shape: edge)),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
            foregroundColor: rokBone,
            textStyle: button.copyWith(fontSize: 14.5),
            shape: edge)),
    bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: rokGraphite,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)))),
    snackBarTheme: SnackBarThemeData(
        backgroundColor: rokSurface2,
        behavior: SnackBarBehavior.floating,
        contentTextStyle: const TextStyle(
            fontFamily: rokFont, color: rokBone, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    popupMenuTheme: const PopupMenuThemeData(color: rokSurface2),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: rokBrass),
  );
}

/// A small labelled value that sits beside a board: the clock, the level.
class RokStatChip extends StatelessWidget {
  const RokStatChip(
      {super.key, required this.icon, required this.value, this.label});

  final IconData icon;
  final String value;
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: rokSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: rokBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 15, color: const Color(0xffd9b77e)),
          const SizedBox(width: 7),
          if (label != null) ...[
            LText(label!, style: RokText.caption.copyWith(color: rokFaint)),
            const SizedBox(width: 5),
          ],
          Text(value,
              style: RokText.caption.copyWith(
                  color: rokBone,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  fontFeatures: rokTabular)),
        ]),
      );
}

/// The frame every board sits in: a lit wooden bevel, a thin brass edge and
/// the shadow that lifts it off the page. The play screen had it and the
/// puzzle screens did not, so the same board looked like two products.
class RokBoardFrame extends StatelessWidget {
  const RokBoardFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff8f5b2e), Color(0xff3a1a0d)],
          ),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: const Color(0xffb9874f), width: 1.2),
          boxShadow: const [
            BoxShadow(
                color: Colors.black54, blurRadius: 18, offset: Offset(0, 9)),
            BoxShadow(color: Color(0x55301a0c), blurRadius: 2, spreadRadius: 2),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child:
              ClipRRect(borderRadius: BorderRadius.circular(2), child: child),
        ),
      );
}

/// The shell every bottom sheet in ROK wears: the board's own dark wood, a
/// grab handle, and a titled header. Sheets used to be bone-coloured panels
/// on a dark wooden app, which read as borrowed from somewhere else.
class RokSheet extends StatelessWidget {
  const RokSheet({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    this.note,
    this.onBack,
  });

  final IconData icon;
  final String title;
  final String? note;
  final Widget child;

  /// When a sheet has steps, going back is a step back inside it rather than
  /// closing it and making the player start again from the card.
  final VoidCallback? onBack;

  static const border = rokBorder;
  static const muted = rokMuted;

  @override
  Widget build(BuildContext context) => Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .78),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        decoration: const BoxDecoration(
          color: rokGraphite,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: rokBorder)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xff6b5644),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 18),
            Row(children: [
              if (onBack != null)
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: rokBone,
                  tooltip: 'Geri',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 40, minHeight: 40),
                )
              else
                RokSheetMark(icon),
              const SizedBox(width: 12),
              Expanded(
                child:
                    LText(title, style: RokText.heading.copyWith(fontSize: 19)),
              ),
            ]),
            if (note != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: LText(note!, style: RokText.caption),
              ),
            ],
            const SizedBox(height: 16),
            Flexible(child: child),
          ],
        ),
      );
}

/// The mark a sheet's title begins with.
class RokSheetMark extends StatelessWidget {
  const RokSheetMark(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: rokSurface2, borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: rokBrass, size: 22),
      );
}

/// A tappable row inside a [RokSheet].
class RokSheetRow extends StatelessWidget {
  const RokSheetRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.icon,
    this.trailing,
  });

  final String title, subtitle;
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Material(
        color: rokSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: rokBorder)),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(children: [
              if (icon != null) ...[
                RokSheetMark(icon!),
                const SizedBox(width: 14),
              ] else
                const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LText(title, style: RokText.label),
                    const SizedBox(height: 1),
                    LText(subtitle, style: RokText.caption),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing ??
                  const Icon(Icons.chevron_right_rounded,
                      color: rokFaint, size: 22),
            ]),
          ),
        ),
      );
}

/// Default page surface for every new ROK screen, including its app bar.
class RokScaffold extends StatelessWidget {
  const RokScaffold(
      {super.key,
      this.appBar,
      required this.body,
      this.backgroundColor,
      this.extendBodyBehindAppBar = false,
      this.resizeToAvoidBottomInset});
  final AppBar? appBar;
  final Widget body;
  final Color? backgroundColor;
  final bool extendBodyBehindAppBar;
  final bool? resizeToAvoidBottomInset;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: rokWood,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: extendBodyBehindAppBar,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        appBar: appBar == null
            ? null
            : AppBar(
                title: appBar!.title,
                centerTitle: false,
                titleSpacing: appBar!.automaticallyImplyLeading ? null : 20,
                titleTextStyle: const TextStyle(
                    fontFamily: rokFont,
                    color: rokBone,
                    fontSize: 20,
                    letterSpacing: -.3,
                    fontWeight: FontWeight.w700),
                actions: appBar!.actions,
                leading: appBar!.leading,
                automaticallyImplyLeading: appBar!.automaticallyImplyLeading,
                backgroundColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                foregroundColor: rokBone,
                elevation: 0,
                scrolledUnderElevation: 0,
                systemOverlayStyle: SystemUiOverlayStyle.light
                    .copyWith(statusBarColor: Colors.transparent)),
        body: body,
      ));
}
