import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';

typedef SensorReading = ({double x, double y, double z});

final gyroscopeProvider = StreamProvider.autoDispose<SensorReading>(
  (ref) => gyroscopeEventStream().map((e) => (x: e.x, y: e.y, z: e.z)),
);

/// Aceleración del usuario, sin la gravedad.
final accelerometerProvider = StreamProvider.autoDispose<SensorReading>(
  (ref) => userAccelerometerEventStream().map((e) => (x: e.x, y: e.y, z: e.z)),
);

final magnetometerProvider = StreamProvider.autoDispose<SensorReading>(
  (ref) => magnetometerEventStream().map((e) => (x: e.x, y: e.y, z: e.z)),
);

/// Rumbo en grados; null si el dispositivo no tiene los sensores necesarios.
final compassProvider = StreamProvider.autoDispose<double?>(
  (ref) => FlutterCompass.events!.map((event) => event.heading),
);
