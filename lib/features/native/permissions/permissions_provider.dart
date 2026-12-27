import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppPermission {
  camera('Cámara', Permission.camera),
  photos('Galería de fotos', Permission.photos),
  location('Ubicación', Permission.locationWhenInUse),
  sensors('Sensores', Permission.sensors),
  notifications('Notificaciones', Permission.notification);

  const AppPermission(this.label, this.permission);

  final String label;
  final Permission permission;
}

class PermissionsState {
  const PermissionsState([this._statuses = const {}]);

  final Map<AppPermission, PermissionStatus> _statuses;

  PermissionStatus statusOf(AppPermission permission) =>
      _statuses[permission] ?? PermissionStatus.denied;

  bool isGranted(AppPermission permission) {
    final status = statusOf(permission);
    return status.isGranted || status.isLimited;
  }

  PermissionsState withStatus(
    AppPermission permission,
    PermissionStatus status,
  ) => PermissionsState({..._statuses, permission: status});
}

class PermissionsNotifier extends Notifier<PermissionsState> {
  @override
  PermissionsState build() => const PermissionsState();

  /// Consulta el estado actual sin mostrar diálogos.
  Future<void> check() async {
    final statuses = await Future.wait(
      AppPermission.values.map((p) => p.permission.status),
    );
    if (!ref.mounted) return;

    state = PermissionsState(Map.fromIterables(AppPermission.values, statuses));
  }

  Future<void> request(AppPermission permission) async {
    final status = await permission.permission.request();
    if (!ref.mounted) return;

    state = state.withStatus(permission, status);
    if (status.isPermanentlyDenied) await openAppSettings();
  }
}

final permissionsProvider =
    NotifierProvider<PermissionsNotifier, PermissionsState>(
      PermissionsNotifier.new,
    );
