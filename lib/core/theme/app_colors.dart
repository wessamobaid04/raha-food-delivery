import 'package:flutter/material.dart';

/// The three brand colors everything else is derived from.
abstract final class Brand {
  static const brown = Color(0xFF3B2418);
  static const cream = Color(0xFFF2E8DA);
  static const blue = Color(0xFF8EC5FF);

  /// Text and icons on [blue]; white is unreadable on it.
  static const onBlue = Color(0xFF1D2F45);
}

/// Semantic colors resolved for light and dark appearance. Widgets read them
/// through `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.highlight,
    required this.onHighlight,
    required this.background,
    required this.groupedBackground,
    required this.card,
    required this.elevatedCard,
    required this.fill,
    required this.secondaryFill,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.separator,
    required this.success,
    required this.info,
    required this.destructive,
    required this.glass,
    required this.glassBorder,
    required this.shadow,
    required this.glowWarm,
    required this.glowCool,
  });

  static const light = AppColors(
    accent: Brand.brown,
    onAccent: Brand.cream,
    accentSoft: Color(0x1A3B2418),
    highlight: Brand.blue,
    onHighlight: Brand.onBlue,
    background: Brand.cream,
    groupedBackground: Brand.cream,
    card: Color(0xFFFBF6EE),
    elevatedCard: Color(0xFFFFFFFF),
    fill: Color(0x143B2418),
    secondaryFill: Color(0x243B2418),
    label: Brand.brown,
    secondaryLabel: Color(0xFF7A6252),
    tertiaryLabel: Color(0xFFB8A48F),
    separator: Color(0xFFE2D3BF),
    success: Color(0xFF2E7D4F),
    info: Color(0xFF2F6FB5),
    destructive: Color(0xFFC0392B),
    glass: Color(0xD9FBF6EE),
    glassBorder: Color(0x1F3B2418),
    shadow: Color(0x1F3B2418),
    glowWarm: Color(0xFFE9DBC8),
    glowCool: Color(0x598EC5FF),
  );

  static const dark = AppColors(
    accent: Brand.blue,
    onAccent: Brand.onBlue,
    accentSoft: Color(0x2E8EC5FF),
    highlight: Brand.blue,
    onHighlight: Brand.onBlue,
    background: Color(0xFF1E120C),
    groupedBackground: Color(0xFF1E120C),
    card: Color(0xFF2B1B13),
    elevatedCard: Brand.brown,
    fill: Color(0x1FF2E8DA),
    secondaryFill: Color(0x2EF2E8DA),
    label: Brand.cream,
    secondaryLabel: Color(0xFFB8A48F),
    tertiaryLabel: Color(0xFF7A6252),
    separator: Color(0x24F2E8DA),
    success: Color(0xFF6FCF97),
    info: Brand.blue,
    destructive: Color(0xFFFF6B5E),
    glass: Color(0xC72B1B13),
    glassBorder: Color(0x24F2E8DA),
    shadow: Color(0x80000000),
    glowWarm: Brand.brown,
    glowCool: Color(0xFF1F3550),
  );

  /// Tint for primary buttons, selected tabs and links: brown on cream in
  /// light mode, baby blue in dark mode.
  final Color accent;
  final Color onAccent;

  /// Accent at low opacity, for tinted buttons and icon wells.
  final Color accentSoft;

  /// Baby blue in both modes, for the few things that should pop: the
  /// order-tracking ring, badges, the avatar.
  final Color highlight;
  final Color onHighlight;

  final Color background;

  /// Page background behind cards.
  final Color groupedBackground;
  final Color card;
  final Color elevatedCard;

  /// Fill for search fields, chips and steppers.
  final Color fill;
  final Color secondaryFill;
  final Color label;
  final Color secondaryLabel;
  final Color tertiaryLabel;
  final Color separator;
  final Color success;

  /// Readable blue for text: darker than [highlight] in light mode.
  final Color info;
  final Color destructive;

  /// Translucent tint laid over a blur for floating bars.
  final Color glass;
  final Color glassBorder;
  final Color shadow;

  /// Soft decorative circles behind the Home screen.
  final Color glowWarm;
  final Color glowCool;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentSoft: mix(accentSoft, other.accentSoft),
      highlight: mix(highlight, other.highlight),
      onHighlight: mix(onHighlight, other.onHighlight),
      background: mix(background, other.background),
      groupedBackground: mix(groupedBackground, other.groupedBackground),
      card: mix(card, other.card),
      elevatedCard: mix(elevatedCard, other.elevatedCard),
      fill: mix(fill, other.fill),
      secondaryFill: mix(secondaryFill, other.secondaryFill),
      label: mix(label, other.label),
      secondaryLabel: mix(secondaryLabel, other.secondaryLabel),
      tertiaryLabel: mix(tertiaryLabel, other.tertiaryLabel),
      separator: mix(separator, other.separator),
      success: mix(success, other.success),
      info: mix(info, other.info),
      destructive: mix(destructive, other.destructive),
      glass: mix(glass, other.glass),
      glassBorder: mix(glassBorder, other.glassBorder),
      shadow: mix(shadow, other.shadow),
      glowWarm: mix(glowWarm, other.glowWarm),
      glowCool: mix(glowCool, other.glowCool),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
