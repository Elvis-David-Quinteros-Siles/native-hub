import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/graphics/svg_path.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/bottom_panel.dart';
import 'sensors_providers.dart';

enum MotionSensor {
  gyroscope('Giro', 'Qué tan rápido gira', 'rad/s', 2, 3),
  accelerometer('Empuje', 'Cuánto lo empujas, sin la gravedad', 'm/s²', 1, 8),
  magnetometer('Imán', 'El campo magnético a su alrededor', 'µT', 0, 60);

  const MotionSensor(
    this.label,
    this.description,
    this.unit,
    this.digits,
    this.range,
  );

  final String label;
  final String description;
  final String unit;
  final int digits;

  /// Valor de un eje que estira su flecha al máximo.
  final double range;

  StreamProvider<SensorReading> get provider => switch (this) {
    gyroscope => gyroscopeProvider,
    accelerometer => accelerometerProvider,
    magnetometer => magnetometerProvider,
  };
}

/// Lecturas que caben en los 10 segundos de la gráfica.
final _historyLength =
    const Duration(seconds: 10).inMilliseconds ~/ sensorPeriod.inMilliseconds;

class MotionScreen extends ConsumerStatefulWidget {
  const MotionScreen({super.key});

  @override
  ConsumerState<MotionScreen> createState() => _MotionScreenState();
}

class _MotionScreenState extends ConsumerState<MotionScreen> {
  var _sensor = MotionSensor.gyroscope;
  var _history = <double>[];

  void _select(MotionSensor sensor) {
    if (sensor == _sensor) return;
    setState(() {
      _sensor = sensor;
      _history = [];
    });
  }

  void _record(SensorReading reading) {
    final from = max(0, _history.length + 1 - _historyLength);
    setState(() => _history = [..._history.skip(from), reading.magnitude]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    ref.listen(_sensor.provider, (_, next) {
      if (next case AsyncData(:final value)) _record(value);
    });

    return Scaffold(
      backgroundColor: colors.sky,
      appBar: AppBar(
        title: const Text('Movimiento'),
        actions: [
          TextButton(
            onPressed: () => context.push('/motion/ball'),
            child: const Text('Pelota'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: AsyncBody(
              value: ref.watch(_sensor.provider),
              builder: (reading) =>
                  _LiveReading(sensor: _sensor, reading: reading),
            ),
          ),
          BottomPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 104,
                  child: CustomPaint(
                    painter: _HistoryPainter(
                      values: _history,
                      minSpan: _sensor.range / 6,
                      line: colors.line,
                      accent: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.coral
                          : AppColors.red,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Últimos 10 segundos',
                  style: TextStyle(color: colors.muted),
                ),
                const SizedBox(height: 14),
                _SensorTabs(selected: _sensor, onSelected: _select),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveReading extends StatelessWidget {
  const _LiveReading({required this.sensor, required this.reading});

  final MotionSensor sensor;
  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text.rich(
                  TextSpan(
                    text: decimal(reading.magnitude, sensor.digits),
                    children: [
                      TextSpan(text: ' ${sensor.unit}', style: serif(30)),
                    ],
                  ),
                  style: serif(84, height: 1),
                ),
              ),
              Text(
                sensor.description,
                style: TextStyle(fontSize: 16, color: colors.muted),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 390 / 286,
              child: CustomPaint(
                painter: _AxesPainter(
                  reading: reading,
                  range: sensor.range,
                  isDark: Theme.of(context).brightness == Brightness.dark,
                  ink: colors.ink,
                  accent: colors.accent,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SensorTabs extends StatelessWidget {
  const _SensorTabs({required this.selected, required this.onSelected});

  final MotionSensor selected;
  final ValueChanged<MotionSensor> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.ground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          for (final sensor in MotionSensor.values)
            Expanded(
              child: Semantics(
                selected: sensor == selected,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: sensor == selected ? colors.ink : null,
                    foregroundColor: sensor == selected
                        ? colors.surface
                        : colors.muted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => onSelected(sensor),
                  child: Text(sensor.label),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Un teléfono tumbado con una flecha por eje, en un lienzo de 390 × 286.
class _AxesPainter extends CustomPainter {
  const _AxesPainter({
    required this.reading,
    required this.range,
    required this.isDark,
    required this.ink,
    required this.accent,
  });

  final SensorReading reading;
  final double range;
  final bool isDark;
  final Color ink;
  final Color accent;

  static const _origin = Offset(207, 146);
  static final _case = svgPath(
    'M118 176l96-92a16 16 0 0 1 14-4l66 14a10 10 0 0 1 5 17l-98 96'
    'a16 16 0 0 1-14 4l-64-16a11 11 0 0 1-5-19z',
  );
  static final _screen = svgPath(
    'M134 176l84-80a12 12 0 0 1 10-3l50 11a7 7 0 0 1 3 12l-85 83'
    'a12 12 0 0 1-10 3l-50-13a8 8 0 0 1-2-13z',
  );
  static final _shine = svgPath(
    'M134 176l84-80a12 12 0 0 1 10-3l24 5-98 97-18-5a8 8 0 0 1-2-14z',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 390)
      ..drawOval(
        const Rect.fromLTWH(70, 210, 260, 52),
        fill(isDark ? const Color(0xFF12191D) : const Color(0xFF9FC6DD)),
      )
      ..drawPath(_case, fill(const Color(0xFF0B1114)))
      ..drawPath(_case, stroke(const Color(0xFF5B6F7B), isDark ? 2 : 0.5))
      ..drawPath(_screen, fill(const Color(0xFF285A78)))
      ..drawPath(_shine, fill(const Color(0xFF3F7796)));

    _drawAxis(canvas, 'X', reading.x, const Offset(118, 38), accent, accent);
    _drawAxis(canvas, 'Y', reading.y, const Offset(96, -92), ink, ink);
    _drawAxis(
      canvas,
      'Z',
      reading.z,
      const Offset(-14, -112),
      isDark ? AppColors.ice : Colors.white,
      ink,
    );
    canvas.drawCircle(_origin, 9, fill(Colors.white));
  }

  /// La flecha crece con el valor y apunta al lado contrario si es negativo.
  void _drawAxis(
    Canvas canvas,
    String name,
    double value,
    Offset direction,
    Color color,
    Color labelColor,
  ) {
    final length = (value / range).clamp(-1.0, 1.0);
    canvas
      ..drawLine(
        _origin,
        _origin + direction,
        stroke(color.withValues(alpha: 0.35), 2),
      )
      ..drawLine(
        _origin,
        _origin + direction * (length < 0 ? length * 0.6 : length),
        stroke(color, 7),
      );

    final label = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: name,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: labelColor,
        ),
      ),
    )..layout();
    label
      ..paint(
        canvas,
        _origin +
            direction +
            direction / direction.distance * 16 -
            Offset(label.width / 2, label.height / 2),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_AxesPainter oldDelegate) => true;
}

class _HistoryPainter extends CustomPainter {
  const _HistoryPainter({
    required this.values,
    required this.minSpan,
    required this.line,
    required this.accent,
  });

  final List<double> values;

  /// Evita que el ruido de un sensor quieto llene toda la gráfica.
  final double minSpan;
  final Color line;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      stroke(line, 2),
    );
    if (values.length < 2) return;

    final low = values.reduce(min);
    final span = max(values.reduce(max) - low, minSpan);
    final step = size.width / (_historyLength - 1);
    final start = size.width - step * (values.length - 1);

    final path = Path();
    for (final (i, value) in values.indexed) {
      final x = start + step * i;
      final y = size.height - 6 - (value - low) / span * (size.height - 12);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, stroke(accent, 3.5));
  }

  @override
  bool shouldRepaint(_HistoryPainter oldDelegate) => true;
}

class GyroscopeBallScreen extends ConsumerWidget {
  const GyroscopeBallScreen({super.key});

  static const _size = 64.0;
  static const _sensitivity = 150;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.colors.sky,
      appBar: AppBar(title: const Text('Pelota')),
      body: AsyncBody(
        value: ref.watch(gyroscopeProvider),
        builder: (reading) => LayoutBuilder(
          builder: (context, constraints) {
            final maxLeft = max(0.0, constraints.maxWidth - _size);
            final maxTop = max(0.0, constraints.maxHeight - _size);

            return Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'Gira el teléfono de golpe para lanzarla.',
                    style: TextStyle(fontSize: 16, color: context.colors.muted),
                  ),
                ),
                AnimatedPositioned(
                  left: (maxLeft / 2 + reading.y * _sensitivity).clamp(
                    0,
                    maxLeft,
                  ),
                  top: (maxTop / 2 + reading.x * _sensitivity).clamp(0, maxTop),
                  curve: Curves.easeInOut,
                  duration: const Duration(seconds: 1),
                  child: const CircleAvatar(
                    radius: _size / 2,
                    backgroundColor: AppColors.red,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
