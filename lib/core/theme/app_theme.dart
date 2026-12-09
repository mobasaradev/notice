import 'package:material_ui/material_ui.dart';

abstract final class AppPalette {
  static const brand = Color(0xFF0891B2);
  static const tint = Color(0xFFE6F6FA);
  static const ink = Color(0xFF0F2530);
  static const danger = Color(0xFFE5484D);

  static const brandStrong = Color(0xFF0E7490);

  static const amber = Color(0xFFF5B942);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const radius = 16.0;
  static const maxContentWidth = 640.0;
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
      surfaceContainerHighest: Color(0xFFE3E6EA),
    ),
    AppPalette.amber,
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
      surfaceContainerHighest: Color(0xFF2C3A42),
    ),
    Color(0xFF8A5A00),
  );

  static ThemeData _build(ColorScheme scheme, Color snackbarAction) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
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
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.onSurfaceVariant.withValues(alpha: 0.6)),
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
        actionTextColor: snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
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
