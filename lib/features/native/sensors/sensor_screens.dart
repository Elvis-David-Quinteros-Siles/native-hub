import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_body.dart';
import 'sensors_providers.dart';

class GyroscopeScreen extends ConsumerWidget {
  const GyroscopeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SensorScaffold(
    title: 'Giroscopio',
    reading: ref.watch(gyroscopeProvider),
  );
}

class AccelerometerScreen extends ConsumerWidget {
  const AccelerometerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SensorScaffold(
    title: 'Acelerómetro',
    reading: ref.watch(accelerometerProvider),
  );
}

class MagnetometerScreen extends ConsumerWidget {
  const MagnetometerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SensorScaffold(
    title: 'Magnetómetro',
    reading: ref.watch(magnetometerProvider),
  );
}

class _SensorScaffold extends StatelessWidget {
  const _SensorScaffold({required this.title, required this.reading});

  final String title;
  final AsyncValue<SensorReading> reading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AsyncBody(
        value: reading,
        builder: (value) => Center(child: _ReadingText(value)),
      ),
    );
  }
}

class _ReadingText extends StatelessWidget {
  const _ReadingText(this.reading);

  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    return Text(
      'x: ${reading.x.toStringAsFixed(2)}\n'
      'y: ${reading.y.toStringAsFixed(2)}\n'
      'z: ${reading.z.toStringAsFixed(2)}',
      style: const TextStyle(fontSize: 30),
    );
  }
}

class GyroscopeBallScreen extends ConsumerWidget {
  const GyroscopeBallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pelota con giroscopio')),
      body: AsyncBody(
        value: ref.watch(gyroscopeProvider),
        builder: (value) => _MovingBall(reading: value),
      ),
    );
  }
}

class _MovingBall extends StatelessWidget {
  const _MovingBall({required this.reading});

  static const _size = 50.0;
  static const _sensitivity = 150;

  final SensorReading reading;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxLeft = constraints.maxWidth - _size;
        final maxTop = constraints.maxHeight - _size;

        return Stack(
          alignment: Alignment.center,
          children: [
            AnimatedPositioned(
              left: (maxLeft / 2 + reading.y * _sensitivity).clamp(0, maxLeft),
              top: (maxTop / 2 + reading.x * _sensitivity).clamp(0, maxTop),
              curve: Curves.easeInOut,
              duration: const Duration(seconds: 1),
              child: const CircleAvatar(
                radius: _size / 2,
                backgroundColor: Colors.blue,
              ),
            ),
            _ReadingText(reading),
          ],
        );
      },
    );
  }
}
