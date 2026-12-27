import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/widgets/async_body.dart';

class LocationException implements Exception, UserMessage {
  const LocationException(this.message);

  @override
  final String message;
}

typedef UserPosition = ({LatLng point, double accuracy});

/// Posición en vivo. El permiso se pide antes, con `PermissionGate`.
final userPositionProvider = StreamProvider.autoDispose<UserPosition>((
  ref,
) async* {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException(
      'La ubicación del teléfono está apagada. Enciéndela y reintenta.',
    );
  }
  yield* Geolocator.getPositionStream().map(
    (position) => (
      point: LatLng(position.latitude, position.longitude),
      accuracy: position.accuracy,
    ),
  );
});

class MapState {
  const MapState({
    this.followUser = true,
    this.markers = const {},
    this.trail = const [],
  });

  final bool followUser;
  final Set<Marker> markers;

  /// Recorrido hecho mientras la app te seguía.
  final List<LatLng> trail;

  MapState copyWith({
    bool? followUser,
    Set<Marker>? markers,
    List<LatLng>? trail,
  }) => MapState(
    followUser: followUser ?? this.followUser,
    markers: markers ?? this.markers,
    trail: trail ?? this.trail,
  );
}

class MapNotifier extends Notifier<MapState> {
  GoogleMapController? _controller;
  LatLng? _lastPoint;

  @override
  MapState build() {
    ref.listen(userPositionProvider, (_, next) {
      final point = next.value?.point;
      if (point == null) return;

      _lastPoint = point;
      if (state.followUser) {
        state = state.copyWith(trail: [...state.trail, point]);
        _goTo(point);
      }
    });
    ref.onDispose(() => _controller = null);

    return const MapState();
  }

  void setController(GoogleMapController controller) =>
      _controller = controller;

  void _goTo(LatLng point) =>
      _controller?.animateCamera(CameraUpdate.newLatLngZoom(point, 16));

  void findUser() {
    final point = _lastPoint;
    if (point != null) _goTo(point);
  }

  /// Cada vez que se vuelve a seguir empieza un recorrido nuevo.
  void toggleFollowUser() {
    final follow = !state.followUser;
    final point = _lastPoint;
    state = state.copyWith(followUser: follow, trail: follow ? [?point] : null);
    if (follow) findUser();
  }

  void addMarkerAtUser() {
    final point = _lastPoint;
    if (point != null) addMarker(point, 'Pasaste por aquí');
  }

  void addMarker(LatLng position, String title) {
    final marker = Marker(
      markerId: MarkerId('${state.markers.length}'),
      position: position,
      infoWindow: InfoWindow(title: title),
    );
    state = state.copyWith(markers: {...state.markers, marker});
  }
}

final mapProvider = NotifierProvider.autoDispose<MapNotifier, MapState>(
  MapNotifier.new,
);
