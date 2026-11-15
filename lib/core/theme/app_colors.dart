import 'package:flutter/material.dart';

/// Extension to provide custom industrial palette colors adhering to specs.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final Color safetyOrange;
  final Color charcoal;
  final Color charcoalLight;
  final Color charcoalDark;
  final Color surfaceVariant;
  final Color success;
  final Color warning;
  final Color danger;
  final Color inStock;
  final Color lowStock;
  final Color outOfStock;
  final Color cardBorder;
  final Color subtext;
  final Color priceColor;
  final Color cardBackground;
  final Color textPrimary;
  final Color textSecondary;
  final Color background;
  final Color inputBackground;
  final Color borderLight;

  const AppColorsExtension({
    required this.safetyOrange,
    required this.charcoal,
    required this.charcoalLight,
    required this.charcoalDark,
    required this.surfaceVariant,
    required this.success,
    required this.warning,
    required this.danger,
    required this.inStock,
    required this.lowStock,
    required this.outOfStock,
    required this.cardBorder,
    required this.subtext,
    required this.priceColor,
    required this.cardBackground,
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.inputBackground,
    required this.borderLight,
  });

  Color get primary => safetyOrange;

  static const light = AppColorsExtension(
    safetyOrange: Color(0xFFF57C00),
    charcoal: Color(0xFF263238),
    charcoalLight: Color(0xFF37474F),
    charcoalDark: Color(0xFF1E272C),
    surfaceVariant: Color(0xFFECEFF1),
    success: Color(0xFF2E7D32),
    warning: Color(0xFFED6C02),
    danger: Color(0xFFD32F2F),
    inStock: Color(0xFF2E7D32),
    lowStock: Color(0xFFED6C02),
    outOfStock: Color(0xFFD32F2F),
    cardBorder: Color(0xFFCFD8DC),
    subtext: Color(0xFF546E7A),
    priceColor: Color(0xFF263238),
    cardBackground: Colors.white,
    textPrimary: Color(0xFF263238),
    textSecondary: Color(0xFF546E7A),
    background: Color(0xFFF4F6F8),
    inputBackground: Color(0xFFECEFF1),
    borderLight: Color(0xFFCFD8DC),
  );

  static const dark = AppColorsExtension(
    safetyOrange: Color(0xFFF57C00),
    charcoal: Color(0xFF1C262B),
    charcoalLight: Color(0xFF263238),
    charcoalDark: Color(0xFF121A1E),
    surfaceVariant: Color(0xFF222E34),
    success: Color(0xFF4CAF50),
    warning: Color(0xFFFFA726),
    danger: Color(0xFFEF5350),
    inStock: Color(0xFF4CAF50),
    lowStock: Color(0xFFFFA726),
    outOfStock: Color(0xFFEF5350),
    cardBorder: Color(0xFF2E3D45),
    subtext: Color(0xFF90A4AE),
    priceColor: Color(0xFFFFB74D),
    cardBackground: Color(0xFF1C262B),
    textPrimary: Color(0xFFECEFF1),
    textSecondary: Color(0xFF90A4AE),
    background: Color(0xFF121A1E),
    inputBackground: Color(0xFF162025),
    borderLight: Color(0xFF2E3D45),
  );

  @override
  ThemeExtension<AppColorsExtension> copyWith({
    Color? safetyOrange,
    Color? charcoal,
    Color? charcoalLight,
    Color? charcoalDark,
    Color? surfaceVariant,
    Color? success,
    Color? warning,
    Color? danger,
    Color? inStock,
    Color? lowStock,
    Color? outOfStock,
    Color? cardBorder,
    Color? subtext,
    Color? priceColor,
    Color? cardBackground,
    Color? textPrimary,
    Color? textSecondary,
    Color? background,
    Color? inputBackground,
    Color? borderLight,
  }) {
    return AppColorsExtension(
      safetyOrange: safetyOrange ?? this.safetyOrange,
      charcoal: charcoal ?? this.charcoal,
      charcoalLight: charcoalLight ?? this.charcoalLight,
      charcoalDark: charcoalDark ?? this.charcoalDark,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      inStock: inStock ?? this.inStock,
      lowStock: lowStock ?? this.lowStock,
      outOfStock: outOfStock ?? this.outOfStock,
      cardBorder: cardBorder ?? this.cardBorder,
      subtext: subtext ?? this.subtext,
      priceColor: priceColor ?? this.priceColor,
      cardBackground: cardBackground ?? this.cardBackground,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      background: background ?? this.background,
      inputBackground: inputBackground ?? this.inputBackground,
      borderLight: borderLight ?? this.borderLight,
    );
  }

  @override
  ThemeExtension<AppColorsExtension> lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      safetyOrange: Color.lerp(safetyOrange, other.safetyOrange, t)!,
      charcoal: Color.lerp(charcoal, other.charcoal, t)!,
      charcoalLight: Color.lerp(charcoalLight, other.charcoalLight, t)!,
      charcoalDark: Color.lerp(charcoalDark, other.charcoalDark, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      inStock: Color.lerp(inStock, other.inStock, t)!,
      lowStock: Color.lerp(lowStock, other.lowStock, t)!,
      outOfStock: Color.lerp(outOfStock, other.outOfStock, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtext: Color.lerp(subtext, other.subtext, t)!,
      priceColor: Color.lerp(priceColor, other.priceColor, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      inputBackground: Color.lerp(inputBackground, other.inputBackground, t)!,
      borderLight: Color.lerp(borderLight, other.borderLight, t)!,
    );
  }
}

/// Helper getter on BuildContext for quick access to app theme colors
extension AppColorsHelper on BuildContext {
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ?? AppColorsExtension.light;
}
