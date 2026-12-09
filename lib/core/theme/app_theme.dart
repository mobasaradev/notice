import 'package:flutter/material.dart';

/// The suggested palette from the brief.
abstract final class AppPalette {
  static const brand = Color(0xFF0891B2);
  static const tint = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const danger = Color(0xFFE5484D);

  /// A darker shade of [brand]. White text on [brand] is only 3.7:1, which
  /// fails WCAG AA for small text, so text and filled chips use this (5.4:1).
  static const brandStrong = Color(0xFF0E7490);

  static const amber = Color(0xFFF5B942);
}

/// Spacing and shape tokens. Widgets read these instead of magic numbers.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.xxl = 32,
    this.radius = 16,
    this.maxContentWidth = 640,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double radius;
  final double maxContentWidth;

  @override
  AppSpacing copyWith() => this;

  @override
  AppSpacing lerp(AppSpacing? other, double t) => this;
}

/// Semantic colours that do not exist in [ColorScheme].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.tile,
    required this.onTile,
    required this.skeleton,
    required this.snackbarAction,
    required this.dangerSoft,
    required this.onDangerSoft,
  });

  final Color tile;
  final Color onTile;
  final Color skeleton;
  final Color snackbarAction;
  final Color dangerSoft;
  final Color onDangerSoft;

  @override
  AppColors copyWith({
    Color? tile,
    Color? onTile,
    Color? skeleton,
    Color? snackbarAction,
    Color? dangerSoft,
    Color? onDangerSoft,
  }) => AppColors(
    tile: tile ?? this.tile,
    onTile: onTile ?? this.onTile,
    skeleton: skeleton ?? this.skeleton,
    snackbarAction: snackbarAction ?? this.snackbarAction,
    dangerSoft: dangerSoft ?? this.dangerSoft,
    onDangerSoft: onDangerSoft ?? this.onDangerSoft,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      tile: Color.lerp(tile, other.tile, t)!,
      onTile: Color.lerp(onTile, other.onTile, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      snackbarAction: Color.lerp(snackbarAction, other.snackbarAction, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      onDangerSoft: Color.lerp(onDangerSoft, other.onDangerSoft, t)!,
    );
  }
}

extension ThemeTokens on BuildContext {
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppTheme {
  static final light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: AppPalette.brandStrong,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.tint,
      onPrimaryContainer: AppPalette.ink,
      secondary: AppPalette.brand,
      onSecondary: Colors.white,
      error: AppPalette.danger,
      onError: Colors.white,
      errorContainer: Color(0xFFFDECEC),
      onErrorContainer: Color(0xFF7A1F22),
      surface: Colors.white,
      onSurface: AppPalette.ink,
      onSurfaceVariant: Color(0xFF4F6673),
      outline: Color(0xFFB8C9D1),
      outlineVariant: Color(0xFFDCE7EC),
      inverseSurface: AppPalette.ink,
      onInverseSurface: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainerHighest: Color(0xFFEEF3F5),
    ),
    const AppColors(
      tile: AppPalette.tint,
      onTile: AppPalette.brandStrong,
      skeleton: Color(0xFFE3EAEE),
      snackbarAction: AppPalette.amber,
      dangerSoft: Color(0xFFFDECEC),
      onDangerSoft: AppPalette.danger,
    ),
  );

  static final dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF4FC3DC),
      onPrimary: AppPalette.ink,
      primaryContainer: Color(0xFF17414F),
      onPrimaryContainer: AppPalette.tint,
      secondary: Color(0xFF4FC3DC),
      onSecondary: AppPalette.ink,
      error: Color(0xFFFF6B70),
      onError: Color(0xFF2B0A0B),
      errorContainer: Color(0xFF4A1E21),
      onErrorContainer: Color(0xFFFFD9DA),
      surface: Color(0xFF0B1C25),
      onSurface: AppPalette.tint,
      onSurfaceVariant: Color(0xFF9DB5C0),
      outline: Color(0xFF4A6676),
      outlineVariant: Color(0xFF244452),
      inverseSurface: AppPalette.tint,
      onInverseSurface: AppPalette.ink,
      surfaceContainerLow: AppPalette.ink,
      surfaceContainerHighest: Color(0xFF1B3947),
    ),
    const AppColors(
      tile: Color(0xFF17414F),
      onTile: Color(0xFF4FC3DC),
      skeleton: Color(0xFF1B3947),
      snackbarAction: Color(0xFF8A5A00),
      dangerSoft: Color(0xFF4A1E21),
      onDangerSoft: Color(0xFFFF6B70),
    ),
  );

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    const spacing = AppSpacing();
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [spacing, colors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outline),
        showCheckmark: false,
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        actionTextColor: colors.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(48, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
