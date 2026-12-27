import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/providers/database_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/native/permissions/permissions_provider.dart';

class NativeHubApp extends ConsumerStatefulWidget {
  const NativeHubApp({super.key, required this.router});

  final GoRouter router;

  @override
  ConsumerState<NativeHubApp> createState() => _NativeHubAppState();
}

class _NativeHubAppState extends ConsumerState<NativeHubApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    ref.read(permissionsProvider.notifier).check();
  }

  /// Mientras la app estaba en segundo plano pudieron cambiar los permisos
  /// (desde los ajustes) o los pokémons guardados (desde Workmanager).
  void _onResume() {
    ref.read(permissionsProvider.notifier).check();
    ref.read(appDatabaseProvider).pokemonsDao.refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Native Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: widget.router,
      // Las pantallas sin AppBar no fijan los iconos de la barra de estado y
      // heredarían los de la pantalla anterior.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppTheme.overlay(Theme.of(context).brightness),
        child: child!,
      ),
    );
  }
}
