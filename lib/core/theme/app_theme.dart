import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Colores de Native Hub. En los widgets se leen con `context.colors`.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.sky,
    required this.ground,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.positive,
    required this.part,
  });

  static const red = Color(0xFFD3221A);
  static const coral = Color(0xFFFF5A4F);
  static const ice = Color(0xFFBFDDF0);
  static const night = Color(0xFF080B0D);

  static const light = AppColors(
    sky: ice,
    ground: Color(0xFFE3EFF7),
    surface: Color(0xFFF7FBFE),
    ink: Color(0xFF0B1114),
    muted: Color(0xFF3A4A54),
    line: Color(0xFFA9C8DA),
    accent: Color(0xFFA5160F),
    positive: Color(0xFF036B4E),
    part: Color(0xFF8FB4C9),
  );

  static const dark = AppColors(
    sky: night,
    ground: night,
    surface: Color(0xFF12191D),
    ink: Color(0xFFEEF5FA),
    muted: Color(0xFFA9B6BF),
    line: Color(0xFF26323A),
    accent: coral,
    positive: Color(0xFF6FD3AE),
    part: Color(0xFF7D98A8),
  );

  /// Fondo de las pantallas donde manda un dibujo.
  final Color sky;
  final Color ground;
  final Color surface;
  final Color ink;
  final Color muted;
  final Color line;

  /// Rojo legible como texto sobre [ground], [sky] y [surface].
  final Color accent;
  final Color positive;

  /// Piezas del teléfono sin seleccionar.
  final Color part;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;

    return AppColors(
      sky: mix(sky, other.sky),
      ground: mix(ground, other.ground),
      surface: mix(surface, other.surface),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      accent: mix(accent, other.accent),
      positive: mix(positive, other.positive),
      part: mix(part, other.part),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

/// Títulos y cifras grandes.
TextStyle serif(double size, {Color? color, double height = 1.05}) => TextStyle(
  fontFamily: 'InstrumentSerif',
  fontSize: size,
  height: height,
  color: color,
  fontWeight: FontWeight.w400,
  letterSpacing: 0,
);

abstract final class AppTheme {
  static final light = _build(Brightness.light, AppColors.light);
  static final dark = _build(Brightness.dark, AppColors.dark);

  /// Iconos de la barra de estado que se leen sobre un fondo [brightness].
  static SystemUiOverlayStyle overlay(Brightness brightness) {
    final icons = brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
    );
  }

  static ThemeData _build(Brightness brightness, AppColors colors) {
    const strong = TextStyle(
      fontFamily: 'Inter',
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    OutlineInputBorder inputBorder(Color color, [double width = 1.5]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      brightness: brightness,
      fontFamily: 'Inter',
      extensions: [colors],
      scaffoldBackgroundColor: colors.ground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.red,
        brightness: brightness,
        primary: AppColors.red,
        onPrimary: Colors.white,
        surface: colors.surface,
        onSurface: colors.ink,
        onSurfaceVariant: colors.muted,
        outline: colors.muted,
        outlineVariant: colors.line,
        error: colors.accent,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        // Con fondo transparente, AppBar supondría siempre un fondo oscuro.
        systemOverlayStyle: overlay(brightness),
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        toolbarHeight: 64,
        titleTextStyle: serif(34, color: colors.ink, height: 1.1),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: strong,
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          side: BorderSide(color: colors.ink, width: 1.5),
          textStyle: strong.copyWith(fontSize: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.ink,
          minimumSize: const Size(48, 48),
          textStyle: strong,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.ink,
        foregroundColor: colors.ground,
        elevation: 0,
        highlightElevation: 0,
        extendedTextStyle: strong.copyWith(fontSize: 17),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(color: colors.muted),
        enabledBorder: inputBorder(const Color(0xFF6B8797)),
        focusedBorder: inputBorder(colors.ink, 2),
        errorBorder: inputBorder(colors.accent),
        focusedErrorBorder: inputBorder(colors.accent, 2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.ground
              : colors.muted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.ink
              : colors.surface,
        ),
        trackOutlineColor: WidgetStatePropertyAll(colors.muted),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light
            ? colors.ink
            : const Color(0xFF26323A),
        contentTextStyle: const TextStyle(
          fontFamily: 'Inter',
          color: Colors.white,
        ),
        actionTextColor: AppColors.ice,
        shape: shape,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        height: 76,
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.accent
                : colors.muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.accent : colors.muted,
          );
        }),
      ),
    );
  }
}
