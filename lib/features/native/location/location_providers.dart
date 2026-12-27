import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Comprueba (y pide si hace falta) el permiso una sola vez para todos los
/// providers de ubicación: dos solicitudes simultáneas hacen fallar al plugin.
final _locationAccessProvider = FutureProvider.autoDispose<void>((ref) async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException('El servicio de ubicación está desactivado');
  }

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  switch (permission) {
    case LocationPermission.denied:
      throw const LocationException('Permiso de ubicación denegado');
    case LocationPermission.deniedForever:
      throw const LocationException(
        'Permiso de ubicación bloqueado. Actívalo en los ajustes del sistema.',
      );
    default:
  }
});

final userLocationProvider = FutureProvider.autoDispose<LatLng>((ref) async {
  await ref.watch(_locationAccessProvider.future);
  final position = await Geolocator.getCurrentPosition();
  return LatLng(position.latitude, position.longitude);
});

final watchLocationProvider = StreamProvider.autoDispose<LatLng>((ref) async* {
  await ref.watch(_locationAccessProvider.future);
  yield* Geolocator.getPositionStream().map(
    (position) => LatLng(position.latitude, position.longitude),
  );
});

typedef MapState = ({bool followUser, Set<Marker> markers});

class MapNotifier extends Notifier<MapState> {
  GoogleMapController? _controller;
  LatLng? _lastLocation;

  @override
  MapState build() {
    ref.listen(watchLocationProvider, (_, next) {
      final location = next.value;
      if (location == null) return;

      _lastLocation = location;
      if (state.followUser) _goTo(location);
    });
    ref.onDispose(() => _controller = null);

    return (followUser: false, markers: const {});
  }

  void setController(GoogleMapController controller) =>
      _controller = controller;

  void _goTo(LatLng location) =>
      _controller?.animateCamera(CameraUpdate.newLatLngZoom(location, 15));

  void findUser() {
    final location = _lastLocation;
    if (location != null) _goTo(location);
  }

  void toggleFollowUser() {
    state = (followUser: !state.followUser, markers: state.markers);
    if (state.followUser) findUser();
  }

  void addMarkerAtUser() {
    final location = _lastLocation;
    if (location != null) addMarker(location, 'Por aquí pasó el usuario');
  }

  void addMarker(LatLng position, String title) {
    final marker = Marker(
      markerId: MarkerId('${state.markers.length}'),
      position: position,
      infoWindow: InfoWindow(title: title),
    );
    state = (followUser: state.followUser, markers: {...state.markers, marker});
  }
}

final mapProvider = NotifierProvider.autoDispose<MapNotifier, MapState>(
  MapNotifier.new,
);
