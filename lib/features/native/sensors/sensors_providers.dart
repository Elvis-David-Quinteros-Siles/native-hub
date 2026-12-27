import 'dart:math';

import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

typedef SensorReading = ({double x, double y, double z});

extension SensorMagnitude on SensorReading {
  /// Intensidad total, sin importar la dirección.
  double get magnitude => sqrt(x * x + y * y + z * z);
}

/// Tiempo entre lecturas: fluido para la vista y ligero para la batería.
const sensorPeriod = Duration(milliseconds: 100);

final gyroscopeProvider = StreamProvider.autoDispose<SensorReading>(
  (ref) =>
      gyroscopeEventStream(samplingPeriod: sensorPeriod)
          .map((e) => (x: e.x, y: e.y, z: e.z)),
);

/// Aceleración del usuario, sin la gravedad.
final accelerometerProvider = StreamProvider.autoDispose<SensorReading>(
  (ref) =>
      userAccelerometerEventStream(samplingPeriod: sensorPeriod)
          .map((e) => (x: e.x, y: e.y, z: e.z)),
);

final magnetometerProvider = StreamProvider.autoDispose<SensorReading>(
  (ref) =>
      magnetometerEventStream(samplingPeriod: sensorPeriod)
          .map((e) => (x: e.x, y: e.y, z: e.z)),
);

/// Rumbo de 0 a 360 grados; null si faltan los sensores necesarios.
final compassProvider = StreamProvider.autoDispose<double?>(
  (ref) => FlutterCompass.events!.map((event) {
    final heading = event.heading;
    return heading == null ? null : heading % 360;
  }),
);
