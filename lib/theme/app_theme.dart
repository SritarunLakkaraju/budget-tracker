import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Builds the app's light and dark [ThemeData] for the "Mist Blue" design:
/// a calm mist background, white (or slate) cards with soft shadows, a
/// dusty-blue accent, and quiet, polished motion.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light, MoneyColors.light);

  static ThemeData dark() => _build(Brightness.dark, MoneyColors.dark);

  static ThemeData _build(Brightness brightness, MoneyColors money) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: kSeedColor, brightness: brightness);
    final primary = isDark ? const Color(0xFF8FAEDC) : const Color(0xFF5B7DB1);
    final colorScheme = base.copyWith(
      primary: primary,
      onPrimary: isDark ? const Color(0xFF0F1A2B) : Colors.white,
      primaryContainer: isDark ? const Color(0xFF243246) : const Color(0xFFE4ECF7),
      onPrimaryContainer: isDark ? const Color(0xFFD5E2F5) : const Color(0xFF233A5E),
      secondary: isDark ? const Color(0xFF9FB6D6) : const Color(0xFF6E86A8),
      tertiary: isDark ? const Color(0xFF8CC7C0) : const Color(0xFF4F9C94),
      surface: money.background,
      surfaceContainerLow: money.card,
      surfaceContainer: money.card,
      surfaceContainerHigh: isDark ? const Color(0xFF212733) : const Color(0xFFEEF1F6),
      surfaceContainerHighest: isDark ? const Color(0xFF2A3140) : const Color(0xFFE4E8EF),
      onSurface: isDark ? const Color(0xFFE8ECF2) : const Color(0xFF1E2430),
      onSurfaceVariant: isDark ? const Color(0xFF9AA3B2) : const Color(0xFF6B7385),
      outline: isDark ? const Color(0xFF3A4250) : const Color(0xFFCDD3DD),
      outlineVariant: money.cardBorder,
    );

    // `white`/`black` only carry colors; merge in `englishLike` for the
    // actual sizes, weights and line heights.
    final typography = Typography.material2021();
    final baseTextTheme = typography.englishLike.merge(
      isDark ? typography.white : typography.black,
    );
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme).apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: money.background,
      canvasColor: money.background,
      textTheme: textTheme,
      extensions: [money],
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: money.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: money.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: money.cardBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: money.card,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelLarge,
        checkmarkColor: colorScheme.onPrimaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: money.cardBorder),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: money.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: inputBorder(money.cardBorder),
        enabledBorder: inputBorder(money.cardBorder),
        focusedBorder: inputBorder(colorScheme.primary, 1.6),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: money.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: money.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: money.cardBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: money.background,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colorScheme.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        circularTrackColor: colorScheme.surfaceContainerHighest,
        linearTrackColor: colorScheme.surfaceContainerHighest,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: money.card,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: money.cardBorder),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeThroughPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeThroughPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Pushed routes fade in while easing up from 98% scale — the quiet
/// "fade through" transition used throughout the app.
class FadeThroughPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: Tween(begin: 0.98, end: 1.0).animate(curved),
        child: child,
      ),
    );
  }
}

extension MoneyColorsExtension on BuildContext {
  /// Convenience getter so widgets can write `context.moneyColors.income`.
  MoneyColors get moneyColors => Theme.of(this).extension<MoneyColors>() ?? MoneyColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// True when the OS asks for reduced motion; looping animations pause.
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}

/// Standard soft shadow for cards.
List<BoxShadow> softShadow(BuildContext context, {double strength = 1}) {
  final money = context.moneyColors;
  final dark = context.isDarkMode;
  return [
    BoxShadow(
      color: money.shadow.withValues(alpha: (dark ? 0.28 : 0.05) * strength),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
    BoxShadow(
      color: money.shadow.withValues(alpha: (dark ? 0.12 : 0.03) * strength),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];
}
