import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'svg_path.dart';

/// Piezas del teléfono que la app sabe usar.
enum PhonePart { gps, motion, compass, background, fingerprint }

/// Un teléfono visto por dentro, dibujado en un lienzo de 390 × 446.
class PhonePainter extends CustomPainter {
  const PhonePainter({required this.colorOf, this.showLines = false});

  static const size = Size(390, 446);

  /// Zona que ocupa cada pieza, para poder tocarla.
  static const areas = {
    PhonePart.gps: Rect.fromLTRB(110, 8, 280, 40),
    PhonePart.motion: Rect.fromLTRB(114, 156, 180, 218),
    PhonePart.compass: Rect.fromLTRB(192, 48, 270, 126),
    PhonePart.background: Rect.fromLTRB(184, 146, 270, 232),
    PhonePart.fingerprint: Rect.fromLTRB(150, 358, 240, 418),
  };

  final Color Function(PhonePart part) colorOf;

  /// Líneas que unen cada pieza con su etiqueta.
  final bool showLines;

  static const _body = Color(0xFF0B1114);
  static const _plate = Color(0xFF1B252B);
  static const _metal = Color(0xFF3A4A54);
  static const _edge = Color(0xFF5B6F7B);
  static const _lens = Color(0xFF285A78);

  static final _lines = {
    PhonePart.gps: svgPath('M88 34H100L126 22'),
    PhonePart.motion: svgPath('M88 186H122'),
    PhonePart.compass: svgPath('M304 87H258'),
    PhonePart.background: svgPath('M304 189H260'),
    PhonePart.fingerprint: svgPath('M88 388H158'),
  };
  static final _board = svgPath(
    'M188 44h84a8 8 0 0 1 8 8v196a8 8 0 0 1-8 8H118a8 8 0 0 1-8-8v-94'
    'a8 8 0 0 1 8-8h62a8 8 0 0 0 8-8z',
  );
  static final _traces = svgPath(
    'M200 146v-24h14M262 108v30h-16v20M150 178h38v-14M150 206h30v24h36'
    'M224 226v14h40v-60',
  );
  static final _needle = svgPath('M231 75l5 12-5 12-5-12z');
  static final _turn = svgPath('M134 187a11 11 0 1 1 5 9M134 199v-6h6');
  static final _clock = svgPath('M225 178v12l8 5');
  static final _bolt = svgPath('M190 296l-12 20h14l-6 18 18-24h-14l6-14z');
  static final _finger = svgPath(
    'M185 392v-6a10 10 0 0 1 20 0v8M179 390v-4a16 16 0 0 1 32 0v6'
    'M191 398v-11a4 4 0 0 1 8 0v12',
  );
  static final _speaker = svgPath('M252 382h18M252 388h18M252 394h18');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / PhonePainter.size.width);

    RRect box(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

    if (showLines) {
      for (final MapEntry(key: part, value: path) in _lines.entries) {
        canvas.drawPath(path, stroke(colorOf(part), 2));
      }
    }

    canvas
      ..drawRRect(box(92, 6, 206, 432, 36), fill(_body))
      ..drawRRect(box(92, 6, 206, 432, 36), stroke(_edge, 2))
      ..drawRRect(box(101, 15, 188, 414, 28), fill(_plate))
      // Antena
      ..drawLine(
        const Offset(126, 22),
        const Offset(264, 22),
        stroke(colorOf(PhonePart.gps), 7),
      )
      ..drawLine(const Offset(150, 32), const Offset(240, 32), stroke(_edge, 2))
      ..drawRRect(box(110, 44, 68, 92, 20), fill(_metal));

    // Cámaras
    for (final y in const [69.0, 111.0]) {
      canvas
        ..drawCircle(Offset(144, y), 18, fill(_body))
        ..drawCircle(Offset(144, y), 10, fill(_lens))
        ..drawCircle(Offset(139, y - 5), 3, fill(AppColors.ice));
    }

    canvas
      ..drawPath(_board, fill(const Color(0xFF24485A)))
      ..drawPath(_traces, stroke(const Color(0xFF4F7F96), 1.5))
      // Magnetómetro
      ..drawRRect(box(204, 60, 54, 54, 8), fill(colorOf(PhonePart.compass)))
      ..drawCircle(const Offset(231, 87), 15, stroke(_body, 2.5))
      ..drawPath(_needle, fill(_body))
      // Sensor de movimiento
      ..drawRRect(box(122, 164, 46, 46, 8), fill(colorOf(PhonePart.motion)))
      ..drawPath(_turn, stroke(_body, 2.5))
      // Procesador
      ..drawRRect(box(190, 154, 70, 70, 8), fill(colorOf(PhonePart.background)))
      ..drawRRect(box(204, 168, 42, 42, 4), stroke(_body, 2.5))
      ..drawPath(_clock, stroke(_body, 2.5))
      // Batería
      ..drawRRect(box(110, 266, 170, 86, 14), fill(_metal))
      ..drawRRect(box(110, 266, 170, 12, 6), fill(_edge))
      ..drawPath(_bolt, fill(_plate))
      // Lector de huella
      ..drawRRect(
        box(158, 364, 74, 48, 24),
        fill(colorOf(PhonePart.fingerprint)),
      )
      ..drawPath(_finger, stroke(_body, 2.3))
      // Motor de vibración y altavoz
      ..drawRRect(box(112, 372, 34, 32, 8), fill(_metal))
      ..drawRRect(box(244, 372, 34, 32, 8), fill(_metal))
      ..drawPath(_speaker, stroke(_plate, 2.5))
      ..drawLine(
        const Offset(180, 422),
        const Offset(210, 422),
        stroke(_edge, 5),
      );
  }

  @override
  bool shouldRepaint(PhonePainter oldDelegate) => true;
}
