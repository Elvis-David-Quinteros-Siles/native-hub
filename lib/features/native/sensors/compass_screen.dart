import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/svg_path.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import 'sensors_providers.dart';

/// Grados de [from] a [to] por el camino más corto: positivo a la derecha,
/// negativo a la izquierda.
double shortestTurn(double from, double to) => (to - from + 540) % 360 - 180;

/// Vueltas acumuladas para ir de [previous] a [heading] sin dar la vuelta
/// completa al cruzar el norte.
double nextCompassTurns(double turns, double previous, double heading) =>
    turns + shortestTurn(previous, heading) / 360;

String cardinalName(double heading) => const [
  'Norte',
  'Noreste',
  'Este',
  'Sureste',
  'Sur',
  'Suroeste',
  'Oeste',
  'Noroeste',
][(heading / 45).round() % 8];

/// Indicación para volver al rumbo [target].
String courseHint(double heading, double? target) {
  if (target == null) return 'Gira y mira cómo cambia';

  final turn = shortestTurn(heading, target).round();
  if (turn == 0) return 'Vas en el rumbo fijado';
  return 'Gira ${turn.abs()}° a la ${turn > 0 ? 'derecha' : 'izquierda'}';
}

class CompassScreen extends ConsumerWidget {
  const CompassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Theme(
      data: AppTheme.dark,
      child: Scaffold(
        appBar: AppBar(title: const Text('Brújula')),
        body: AsyncBody(
          value: ref.watch(compassProvider),
          builder: (heading) => heading == null
              ? const MessageBody(message: 'Este teléfono no tiene brújula.')
              : _Compass(heading: heading),
        ),
      ),
    );
  }
}

class _Compass extends StatefulWidget {
  const _Compass({required this.heading});

  final double heading;

  @override
  State<_Compass> createState() => _CompassState();
}

class _CompassState extends State<_Compass> {
  late double _turns = widget.heading / 360;
  double? _target;

  @override
  void didUpdateWidget(_Compass oldWidget) {
    super.didUpdateWidget(oldWidget);
    _turns = nextCompassTurns(_turns, oldWidget.heading, widget.heading);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final heading = widget.heading;
    final locked = _target != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${heading.round() % 360}°',
                textScaler: TextScaler.noScaling,
                style: serif(132, height: 0.95),
              ),
              Text(
                cardinalName(heading),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                courseHint(heading, _target),
                style: TextStyle(fontSize: 16, color: colors.muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRect(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // El dial es más ancho que la pantalla a propósito.
                      final size = min(constraints.maxWidth, 480) * 1.2;

                      return OverflowBox(
                        alignment: Alignment.topCenter,
                        minWidth: 0,
                        maxWidth: size,
                        minHeight: 0,
                        maxHeight: size + 28,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomPaint(
                              size: const Size(28, 24),
                              painter: _PointerPainter(colors.ink),
                            ),
                            const SizedBox(height: 4),
                            AnimatedRotation(
                              turns: -_turns,
                              curve: Curves.easeOut,
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 300),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  size: Size.square(size),
                                  painter: _DialPainter(colors),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                left: 20,
                right: 20,
                bottom: 24 + MediaQuery.paddingOf(context).bottom,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.ink,
                    foregroundColor: colors.ground,
                    minimumSize: const Size.fromHeight(58),
                  ),
                  onPressed: () =>
                      setState(() => _target = locked ? null : heading),
                  child: Text(locked ? 'Soltar rumbo' : 'Fijar este rumbo'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(svgPath('M14 24L2 2h24z'), fill(color));

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) => color != oldDelegate.color;
}

/// Dial en un lienzo de 600 × 600, con el norte arriba.
class _DialPainter extends CustomPainter {
  const _DialPainter(this.colors);

  final AppColors colors;

  static const _cardinals = {0: 'N', 90: 'E', 180: 'S', 270: 'O'};

  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(300, 300);
    canvas
      ..scale(size.width / 600)
      ..drawCircle(center, 298, fill(colors.surface))
      ..drawCircle(center, 298, stroke(colors.line, 2))
      ..translate(300, 300);

    final minor = stroke(const Color(0xFF5D6F7A), 2);
    final major = stroke(colors.ink, 3);
    for (var degrees = 0; degrees < 360; degrees += 3) {
      canvas
        ..save()
        ..rotate(degrees * pi / 180);
      final isMajor = degrees % 30 == 0;
      canvas.drawLine(
        const Offset(0, -292),
        Offset(0, isMajor ? -266 : -280),
        isMajor ? major : minor,
      );
      if (isMajor) _drawLabel(canvas, degrees);
      canvas.restore();
    }

    canvas
      ..drawPath(svgPath('M0-188l30 188h-60z'), fill(AppColors.coral))
      ..drawPath(svgPath('M0-188l30 188h-30z'), fill(AppColors.red))
      ..drawPath(svgPath('M0 188l30-188h-60z'), fill(AppColors.ice))
      ..drawPath(svgPath('M0 188l30-188h-30z'), fill(const Color(0xFF8FB4C9)))
      ..drawCircle(Offset.zero, 12, fill(colors.ground));
  }

  void _drawLabel(Canvas canvas, int degrees) {
    final cardinal = _cardinals[degrees];
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: cardinal ?? '$degrees',
        style: cardinal == null
            ? TextStyle(fontFamily: 'Inter', fontSize: 17, color: colors.muted)
            : serif(
                54,
                color: degrees == 0 ? AppColors.coral : colors.ink,
                height: 1,
              ),
      ),
    )..layout();
    painter
      ..paint(
        canvas,
        Offset(-painter.width / 2, cardinal == null ? -256 : -262),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_DialPainter oldDelegate) => colors != oldDelegate.colors;
}
