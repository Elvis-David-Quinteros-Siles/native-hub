import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/bottom_panel.dart';
import '../permissions/permission_gate.dart';
import '../permissions/permissions_provider.dart';
import 'location_providers.dart';

/// Colores de la app sobre el mapa de Google.
const _mapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#dcebf4"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#3a4a54"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#f7fbfe"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#f7fbfe"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#93b8cc"}]},
  {"featureType":"poi","elementType":"labels.icon","stylers":[{"visibility":"off"}]}
]
''';

class MapScreen extends ConsumerWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PermissionGate(
      permission: AppPermission.location,
      title: 'El mapa necesita saber dónde estás',
      reason:
          'Tu ubicación se usa solo mientras miras el mapa. '
          'La app no la guarda.',
      action: 'Permitir ubicación',
      child: Scaffold(
        body: ref.watch(userPositionProvider).hasValue
            ? const _LiveMap()
            : SafeArea(
                child: Stack(
                  children: [
                    AsyncBody(
                      value: ref.watch(userPositionProvider),
                      builder: (_) => const SizedBox(),
                      onRetry: () => ref.invalidate(userPositionProvider),
                    ),
                    const BackButton(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _LiveMap extends ConsumerWidget {
  const _LiveMap();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final map = ref.watch(mapProvider);
    final notifier = ref.read(mapProvider.notifier);
    final position = ref.watch(userPositionProvider).requireValue;
    final markers = map.markers.length;

    return Stack(
      children: [
        Positioned.fill(
          child: GoogleMap(
            style: _mapStyle,
            markers: map.markers,
            polylines: {
              Polyline(
                polylineId: const PolylineId('trail'),
                points: map.trail,
                color: AppColors.red,
                width: 6,
                startCap: Cap.roundCap,
                endCap: Cap.roundCap,
                jointType: JointType.round,
              ),
            },
            initialCameraPosition: CameraPosition(
              target: position.point,
              zoom: 16,
            ),
            // Deja visible el logotipo de Google sobre el panel.
            padding: const EdgeInsets.only(bottom: 200),
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            onMapCreated: notifier.setController,
            onLongPress: (point) => notifier.addMarker(point, 'Tu marca'),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _MapButton(
              icon: Icons.arrow_back,
              tooltip: 'Volver',
              onPressed: () => context.pop(),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  spacing: 10,
                  children: [
                    _MapButton(
                      icon: Icons.my_location,
                      tooltip: 'Ir a mi posición',
                      onPressed: notifier.findUser,
                    ),
                    _MapButton(
                      icon: Icons.directions_walk,
                      tooltip: map.followUser
                          ? 'Dejar de seguirme'
                          : 'Seguirme',
                      isActive: map.followUser,
                      onPressed: notifier.toggleFollowUser,
                    ),
                  ],
                ),
              ),
              BottomPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      map.followUser ? 'Te estoy siguiendo' : 'Estás aquí',
                      style: serif(38),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Precisión de ±${position.accuracy.round()} m.'
                      '${markers == 0 ? '' : ' Dejaste ${plural(markers, 'marca')}.'}',
                      style: TextStyle(
                        fontSize: 16,
                        color: context.colors.muted,
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: notifier.addMarkerAtUser,
                      child: const Text('Dejar una marca aquí'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      isSelected: isActive,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(54),
        backgroundColor: isActive ? colors.ink : colors.surface,
        foregroundColor: isActive ? colors.surface : colors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      icon: Icon(icon),
    );
  }
}
