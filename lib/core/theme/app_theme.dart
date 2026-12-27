import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Se puede sobrescribir en pruebas para no descargar fuentes.
final titleFontProvider = Provider<TextStyle?>(
  (ref) => GoogleFonts.montserratAlternates(),
);

abstract final class AppTheme {
  static const seedColor = Colors.indigo;

  static ThemeData build(Brightness brightness, {TextStyle? titleFont}) {
    return ThemeData(
      brightness: brightness,
      colorSchemeSeed: seedColor,
      textTheme: TextTheme(titleLarge: titleFont),
    );
  }
}
