import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/graphics/phone_painter.dart';
import '../native/biometrics/biometrics_provider.dart';
import '../native/location/location_providers.dart';
import '../native/permissions/permissions_provider.dart';
import '../native/pokemons/providers/pokemons_providers.dart';
import '../native/sensors/sensors_providers.dart';

class SelectedPartNotifier extends Notifier<PhonePart> {
  @override
  PhonePart build() => PhonePart.compass;

  void select(PhonePart part) => state = part;
}

final selectedPartProvider = NotifierProvider<SelectedPartNotifier, PhonePart>(
  SelectedPartNotifier.new,
);

const _unavailable = 'No disponible';

String _read<T>(AsyncValue<T> value, String Function(T data) format) =>
    value.when(data: format, error: (_, _) => _unavailable, loading: () => '…');

/// Dato en vivo de una pieza. Solo se escucha el sensor de la pieza elegida.
final partReadingProvider = Provider.autoDispose.family<String, PhonePart>((
  ref,
  part,
) {
  switch (part) {
    case PhonePart.compass:
      return _read(
        ref.watch(compassProvider),
        (heading) =>
            heading == null ? _unavailable : '${heading.round() % 360}°',
      );
    case PhonePart.motion:
      return _read(
        ref.watch(gyroscopeProvider),
        (reading) => '${decimal(reading.magnitude, 2)} rad/s',
      );
    case PhonePart.gps:
      // Explorar no debe abrir el diálogo de permisos.
      final granted = ref
          .watch(permissionsProvider)
          .isGranted(AppPermission.location);
      if (!granted) return 'Sin permiso';
      return _read(
        ref.watch(userPositionProvider),
        (position) => '±${position.accuracy.round()} m',
      );
    case PhonePart.background:
      return _read(
        ref.watch(savedPokemonsProvider),
        (pokemons) => plural(pokemons.length, 'guardado'),
      );
    case PhonePart.fingerprint:
      return _read(
        ref.watch(canCheckBiometricsProvider),
        (available) => available ? 'Lista' : _unavailable,
      );
  }
});
