import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);
  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.accent,
      onSecondary: c.onAccent,
      error: c.destructive,
      onError: const Color(0xFFFFFFFF),
      surface: c.card,
      onSurface: c.label,
      onSurfaceVariant: c.secondaryLabel,
      outline: c.separator,
      outlineVariant: c.separator,
    );

    final textTheme = const TextTheme(
      displayLarge: AppText.largeTitle,
      displayMedium: AppText.title1,
      displaySmall: AppText.title2,
      headlineLarge: AppText.largeTitle,
      headlineMedium: AppText.title1,
      headlineSmall: AppText.title2,
      titleLarge: AppText.title3,
      titleMedium: AppText.headline,
      titleSmall: AppText.subheadline,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.footnote,
      labelLarge: AppText.headline,
      labelMedium: AppText.footnote,
      labelSmall: AppText.caption1,
    ).apply(bodyColor: c.label, displayColor: c.label);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.groupedBackground,
      canvasColor: c.groupedBackground,
      textTheme: textTheme,
      // iOS controls highlight instead of rippling.
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: c.fill,
      dividerColor: c.separator,
      dividerTheme: DividerThemeData(
        color: c.separator,
        thickness: 0.5,
        space: 0.5,
      ),
      iconTheme: IconThemeData(color: c.accent),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.3),
        selectionHandleColor: c.accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: AppText.body.copyWith(color: c.tertiaryLabel),
        errorStyle: AppText.footnote.copyWith(color: c.destructive),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.groupedBackground,
        foregroundColor: c.label,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: AppText.headline.copyWith(color: c.label),
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final platform in TargetPlatform.values)
            platform: const CupertinoPageTransitionsBuilder(),
        },
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: c.accent,
        primaryContrastingColor: c.onAccent,
        scaffoldBackgroundColor: c.groupedBackground,
        barBackgroundColor: c.groupedBackground.withValues(alpha: 0.82),
        textTheme: CupertinoTextThemeData(
          primaryColor: c.accent,
          textStyle: AppText.body.copyWith(color: c.label),
          actionTextStyle: AppText.body.copyWith(color: c.accent),
          navTitleTextStyle: AppText.headline.copyWith(color: c.label),
          navLargeTitleTextStyle: AppText.largeTitle.copyWith(color: c.label),
          navActionTextStyle: AppText.body.copyWith(color: c.accent),
        ),
      ),
      extensions: [c],
    );
  }
}
