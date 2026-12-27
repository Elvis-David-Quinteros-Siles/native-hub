import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:workmanager/workmanager.dart';

import 'app.dart';
import 'core/plugins/app_shortcuts.dart';
import 'core/router/app_router.dart';
import 'features/native/pokemons/data/background_tasks.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final router = createRouter();

  runApp(
    ProviderScope(
      // Riverpod 3 reintenta solo los providers que fallan. Aquí eso volvería
      // a pedir permisos o anuncios sin que el usuario lo solicite.
      retry: (_, _) => null,
      child: NativeHubApp(router: router),
    ),
  );

  // Tras el primer frame, para no retrasar el arranque y con el router listo.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _guard('Workmanager', () => Workmanager().initialize(callbackDispatcher));
    _guard('AdMob', MobileAds.instance.initialize);
    _guard('Accesos directos', () => AppShortcuts.register(router));
  });
}

/// Un plugin que falle al iniciar no debe impedir usar el resto de la app.
Future<void> _guard(String name, Future<void> Function() init) async {
  try {
    await init();
  } catch (error) {
    debugPrint('No se pudo iniciar $name: $error');
  }
}
