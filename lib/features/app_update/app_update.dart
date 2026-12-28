import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppUpdate {
  const AppUpdate({required this.version, required this.url});

  /// Como se muestra al usuario: «0.1.0-5».
  final String version;
  final Uri url;
}

/// La ficha del portafolio enlaza siempre el APK vigente, y su nombre lleva la
/// versión. Publicar allí basta para que la app avise.
const _projectUrl = 'https://edqs.online/api/v1/projects/native-hub';

// Solo se ofrece descargar desde el almacenamiento propio.
final _apkUrl = RegExp(
  r'^https://storage\.edqs\.online/portfolio-media/apps/'
  r'native-hub-(\d+\.\d+\.\d+)-(\d+)\.apk$',
);

/// La versión de [url], o null si no es más nueva que [installedBuild].
AppUpdate? newerVersion(String url, int installedBuild) {
  final match = _apkUrl.firstMatch(url);
  if (match == null || int.parse(match[2]!) <= installedBuild) return null;

  return AppUpdate(version: '${match[1]}-${match[2]}', url: Uri.parse(url));
}

/// Consulta una vez por arranque. Null si está al día, si no hay conexión o si
/// se cerró el aviso.
class AppUpdateNotifier extends AsyncNotifier<AppUpdate?> {
  @override
  Future<AppUpdate?> build() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;

    try {
      final info = await PackageInfo.fromPlatform();
      final response = await Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ).get<Map<String, dynamic>>(_projectUrl);
      final project = response.data!['data'] as Map<String, dynamic>;

      return newerVersion(
        project['demo_url'] as String,
        int.parse(info.buildNumber),
      );
    } catch (error) {
      debugPrint('No se pudo buscar una versión nueva: $error');
      return null;
    }
  }

  /// Vuelve a avisar en el próximo arranque.
  void dismiss() => state = const AsyncData(null);
}

final appUpdateProvider = AsyncNotifierProvider<AppUpdateNotifier, AppUpdate?>(
  AppUpdateNotifier.new,
);
