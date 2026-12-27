import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Neutral obsidian/zinc dark theme with restrained accents and tabular numbers.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static const Color amoledBlack = Color(0xFF0A0A0B);
  static const Color surfaceBase = Color(0xFF101012);
  static const Color surfaceElevated = Color(0xFF17171A);
  static const Color surfaceCard = Color(0xFF1F1F23);
  static const Color borderSubtle = Color(0xFF27272C);
  static const Color textPrimary = Color(0xFFF4F4F5);

  /// Long texts: pure [textPrimary] glares on black after a few lines.
  static const Color textReading = Color(0xFFD4D4D8);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF71717A);

  /// The outline of a switch that is off (`AppSwitch`).
  static const Color switchOffOutline = Color(0xFF52525B);
  static const Color scoreAmber = Color(0xFFF5A623);

  /// Score tiers (see `AppScoreBadge.semanticColor`): 8+, 6.5+, 5+, below 5.
  static const Color scoreGreat = Color(0xFF4ADE80);
  static const Color scoreGood = Color(0xFFFACC15);
  static const Color scoreFair = Color(0xFFFB923C);
  static const Color scorePoor = Color(0xFFF87171);

  /// Airing: a title releasing, an episode out today.
  static const Color airingGreen = Color(0xFF4ADE80);

  /// Soft colors for the dot of a state.
  static const Color softBlue = Color(0xFF7FB2E5);
  static const Color softTeal = Color(0xFF7CCFC6);
  static const Color softAmber = Color(0xFFE0BE7A);
  static const Color softRed = Color(0xFFD98282);

  /// The color of a list status (AniList's code) on a person's card: soft,
  /// and [accent] for the completed.
  static Color listStatusColor(String status, {required Color accent}) =>
      switch (status) {
        'CURRENT' => softBlue,
        'REPEATING' => softTeal,
        'PLANNING' => softAmber,
        'PAUSED' => const Color(0xFFA99BD9),
        'DROPPED' => softRed,
        _ => accent,
      };

  /// Skeleton placeholders pulse between these two, on the page and on cards.
  static const Color skeletonBase = Color(0x1AFFFFFF);
  static const Color skeletonHighlight = Color(0x2EFFFFFF);

  /// Bottom sheets, dialogs and menus.
  static const Color sheetSurface = Color(0xFF121215);

  /// The brand's own colors (public page, shared images), away from the
  /// accent the user picked.
  static const Color brandInk = Color(0xFF0D1526);
  static const Color brandSun = Color(0xFFFFC02E);
  static const Color brandSky = Color(0xFF3DB4F2);
  static const Color brandCream = Color(0xFFFFF6EA);
  static const Color brandMist = Color(0xFFC7D0E2);

  static const double cardRadius = 18;

  /// A card built around a cover (list, feed, spotlight): one solid color and
  /// a hairline edge. No gradient, translucency or shadow.
  static BoxDecoration coverCardDecoration({double radius = cardRadius}) {
    return BoxDecoration(
      color: surfaceBase,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderSubtle),
    );
  }

  /// A flat block for a data section (numbers, a chart): solid surface, no
  /// edge, glow or shadow. Prefer the `SolidBlock` widget.
  static BoxDecoration solidBlockDecoration({double radius = 16}) {
    return BoxDecoration(
      color: surfaceElevated,
      borderRadius: BorderRadius.circular(radius),
    );
  }

  /// Digits of equal width, for scores, episodes and timers.
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  /// The title of a main tab.
  static const TextStyle tabTitleStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
    color: textPrimary,
  );

  /// The heading of a section ("Trending now").
  static const TextStyle sectionTitleStyle = TextStyle(
    fontSize: 17.5,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    color: textPrimary,
  );

  /// The heading of a block inside a section ("Favorite genres").
  static const TextStyle subSectionTitleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.1,
    color: textPrimary,
  );

  static final Map<AppAccentPreset, ThemeData> _presetCache = {};

  static ThemeData build({required AppAccentPreset preset}) {
    return _presetCache.putIfAbsent(preset, () => _createTheme(preset: preset));
  }

  static ThemeData _createTheme({required AppAccentPreset preset}) {
    final primary = preset.primary;
    final secondary = preset.secondary;

    final colorScheme = ColorScheme.dark(
      primary: primary,
      onPrimary: DynamicColorUtils.contrastText(primary),
      primaryContainer: primary.withValues(alpha: 0.16),
      onPrimaryContainer: primary,
      secondary: secondary,
      onSecondary: DynamicColorUtils.contrastText(secondary),
      secondaryContainer: surfaceCard,
      onSecondaryContainer: textPrimary,
      tertiary: scoreAmber,
      surface: surfaceBase,
      onSurface: textPrimary,
      surfaceContainerLowest: amoledBlack,
      surfaceContainerLow: surfaceBase,
      surfaceContainer: surfaceElevated,
      surfaceContainerHigh: surfaceCard,
      surfaceContainerHighest: const Color(0xFF26262B),
      outline: borderSubtle,
      outlineVariant: const Color(0xFF1C1C20),
      error: const Color(0xFFE5484D),
      onError: Colors.white,
    );

    // Bundled in assets/fonts with every weight in one family, so `fontWeight`
    // works on any text (google_fonts ties each style to a single weight).
    final baseTextTheme = ThemeData.dark().textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: textPrimary,
      displayColor: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: baseTextTheme,
      scaffoldBackgroundColor: amoledBlack,
      // Zoom snapshots both pages into images while animating, so the
      // backdrops are not re-rastered on every frame (120 Hz).
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: ZoomPageTransitionsBuilder()},
      ),
      // Fades 200 ms after a tap. The default one takes 600: the page it opens
      // froze it halfway, and coming back showed the item still lit.
      splashFactory: InkSplash.splashFactory,
      canvasColor: amoledBlack,
      appBarTheme: const AppBarTheme(
        backgroundColor: amoledBlack,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF0D0D0F),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceBase,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0D0D0F),
        indicatorColor: primary.withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? primary : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? primary : textSecondary,
            size: 23,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceElevated,
        selectedColor: primary,
        checkmarkColor: colorScheme.onPrimary,
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(color: primary)
              : const BorderSide(color: borderSubtle),
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          color: textPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fontFamily,
          color: colorScheme.onPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        hintStyle: const TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceElevated,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: primary,
        elevation: 6,
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: sheetSurface,
        surfaceTintColor: Colors.transparent,
        // Edge to edge: no outline, which drew a frame down the screen sides.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: borderSubtle, thickness: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return textMuted.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return DynamicColorUtils.contrastText(primary);
          }
          return const Color(0xFFD4D4D8);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return surfaceCard.withValues(alpha: 0.45);
          }
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return borderSubtle;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return borderSubtle.withValues(alpha: 0.5);
          }
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return const Color(0xFF52525B);
        }),
        trackOutlineWidth: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return 0.0;
          }
          return 1.5;
        }),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: sheetSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        menuPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: sheetSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: borderSubtle),
        ),
      ),
    );
  }
}
