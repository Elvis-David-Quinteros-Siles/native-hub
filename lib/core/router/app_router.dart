import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/explore/explore_screen.dart';
import '../../features/native/ads/ads_screens.dart';
import '../../features/native/badge/badge_screen.dart';
import '../../features/native/biometrics/biometrics_screen.dart';
import '../../features/native/location/map_screen.dart';
import '../../features/native/permissions/permissions_screen.dart';
import '../../features/native/pokemons/screens/collection_screen.dart';
import '../../features/native/pokemons/screens/pokemon_screen.dart';
import '../../features/native/pokemons/screens/pokemons_screen.dart';
import '../../features/native/sensors/compass_screen.dart';
import '../../features/native/sensors/motion_screen.dart';
import '../../features/notes/screens/note_screen.dart';
import '../../features/notes/screens/notes_screen.dart';
import '../../features/riverpod_lab/screens/lab_screens.dart';
import '../shell/app_shell.dart';

GoRouter createRouter({String? initialLocation}) {
  final rootKey = GlobalKey<NavigatorState>();

  /// Pantalla que se abre por encima de la barra inferior.
  GoRoute page(
    String path,
    Widget Function(GoRouterState state) build, {
    List<RouteBase> routes = const [],
  }) => GoRoute(
    path: path,
    parentNavigatorKey: rootKey,
    builder: (_, state) => build(state),
    routes: routes,
  );

  StatefulShellBranch section(
    String path,
    Widget screen, [
    List<RouteBase> routes = const [],
  ]) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen, routes: routes)],
  );

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          section('/', const ExploreScreen()),
          section('/notes', const NotesScreen(), [
            // /notes/new crea una nota; /notes/12 edita la nota 12.
            page(
              ':id',
              (state) =>
                  NoteScreen(noteId: int.tryParse(state.pathParameters['id']!)),
            ),
          ]),
          section('/lab', const LabScreen(), [
            page('guests', (_) => const GuestsScreen()),
          ]),
          section('/permissions', const PermissionsScreen()),
        ],
      ),

      page('/compass', (_) => const CompassScreen()),
      page(
        '/motion',
        (_) => const MotionScreen(),
        routes: [page('ball', (_) => const GyroscopeBallScreen())],
      ),
      page('/map', (_) => const MapScreen()),
      page('/biometrics', (_) => const BiometricsScreen()),
      page('/collection', (_) => const CollectionScreen()),
      // Esta ruta también es el destino de los deep links.
      page(
        '/pokemons',
        (_) => const PokemonsScreen(),
        routes: [
          page(
            ':id',
            (state) => PokemonScreen(pokemonId: state.pathParameters['id']!),
          ),
        ],
      ),
      page('/badge', (_) => const BadgeScreen()),
      page(
        '/ads',
        (_) => const AdsScreen(),
        routes: [
          page('fullscreen', (_) => const InterstitialAdScreen()),
          page('rewarded', (_) => const RewardedAdScreen()),
        ],
      ),
    ],
  );
}
