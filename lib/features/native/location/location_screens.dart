import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_body.dart';
import 'location_providers.dart';

class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ubicación')),
      body: Column(
        children: [
          Expanded(
            child: _LocationValue(
              title: 'Ubicación actual',
              location: ref.watch(userLocationProvider),
            ),
          ),
          Expanded(
            child: _LocationValue(
              title: 'Seguimiento de ubicación',
              location: ref.watch(watchLocationProvider),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationValue extends StatelessWidget {
  const _LocationValue({required this.title, required this.location});

  final String title;
  final AsyncValue<LatLng> location;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 24),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        Expanded(
          child: AsyncBody(
            value: location,
            builder: (value) =>
                Center(child: Text('${value.latitude}, ${value.longitude}')),
          ),
        ),
      ],
    );
  }
}

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapa')),
      body: AsyncBody(
        value: ref.watch(userLocationProvider),
        builder: (location) => GoogleMap(
          initialCameraPosition: CameraPosition(target: location, zoom: 12),
          myLocationEnabled: true,
          zoomControlsEnabled: false,
        ),
      ),
    );
  }
}

class ControlledMapScreen extends ConsumerWidget {
  const ControlledMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AsyncBody(
              value: ref.watch(userLocationProvider),
              builder: (location) => _MapWithControls(initial: location),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IconButton.filledTonal(
                tooltip: 'Volver',
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapWithControls extends ConsumerWidget {
  const _MapWithControls({required this.initial});

  final LatLng initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final map = ref.watch(mapProvider);
    final notifier = ref.read(mapProvider.notifier);

    return Stack(
      children: [
        GoogleMap(
          markers: map.markers,
          initialCameraPosition: CameraPosition(target: initial, zoom: 12),
          myLocationEnabled: true,
          zoomControlsEnabled: false,
          myLocationButtonEnabled: false,
          onMapCreated: notifier.setController,
          onLongPress: (position) =>
              notifier.addMarker(position, 'Marcador personalizado'),
        ),
        Positioned(
          bottom: 40,
          left: 20,
          child: Column(
            children: [
              IconButton.filledTonal(
                tooltip: 'Crear marcador aquí',
                onPressed: notifier.addMarkerAtUser,
                icon: const Icon(Icons.pin_drop),
              ),
              IconButton.filledTonal(
                tooltip: 'Seguir al usuario',
                onPressed: notifier.toggleFollowUser,
                icon: Icon(
                  map.followUser
                      ? Icons.directions_run
                      : Icons.accessibility_new_outlined,
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Ir a mi posición',
                onPressed: notifier.findUser,
                icon: const Icon(Icons.location_searching),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
