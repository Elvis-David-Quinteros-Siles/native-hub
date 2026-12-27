import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/native/ads/ads_screens.dart';
import '../../features/native/badge/badge_screen.dart';
import '../../features/native/biometrics/biometrics_screen.dart';
import '../../features/native/location/location_screens.dart';
import '../../features/native/menu/native_menu_screen.dart';
import '../../features/native/permissions/permissions_screen.dart';
import '../../features/native/pokemons/screens/background_pokemons_screen.dart';
import '../../features/native/pokemons/screens/pokemon_screen.dart';
import '../../features/native/pokemons/screens/pokemons_screen.dart';
import '../../features/native/sensors/compass_screen.dart';
import '../../features/native/sensors/sensor_screens.dart';
import '../../features/notes/screens/note_screen.dart';
import '../../features/notes/screens/notes_screen.dart';
import '../../features/riverpod_lab/screens/lab_screens.dart';

GoRouter createRouter({String? initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),

    // Notas
    GoRoute(
      path: '/notes',
      builder: (_, _) => const NotesScreen(),
      routes: [
        // /notes/new crea una nota; /notes/12 edita la nota 12.
        GoRoute(
          path: ':id',
          builder: (_, state) =>
              NoteScreen(noteId: int.tryParse(state.pathParameters['id']!)),
        ),
      ],
    ),

    // Laboratorio Riverpod
    GoRoute(
      path: '/lab',
      builder: (_, _) => const LabHomeScreen(),
      routes: [
        GoRoute(path: 'provider', builder: (_, _) => const LabProviderScreen()),
        GoRoute(path: 'future', builder: (_, _) => const LabFutureScreen()),
        GoRoute(path: 'stream', builder: (_, _) => const LabStreamScreen()),
        GoRoute(path: 'notifier', builder: (_, _) => const LabNotifierScreen()),
      ],
    ),

    // Recursos nativos
    GoRoute(path: '/native', builder: (_, _) => const NativeMenuScreen()),
    GoRoute(path: '/permissions', builder: (_, _) => const PermissionsScreen()),
    GoRoute(path: '/gyroscope', builder: (_, _) => const GyroscopeScreen()),
    GoRoute(
      path: '/accelerometer',
      builder: (_, _) => const AccelerometerScreen(),
    ),
    GoRoute(
      path: '/magnetometer',
      builder: (_, _) => const MagnetometerScreen(),
    ),
    GoRoute(
      path: '/gyroscope-ball',
      builder: (_, _) => const GyroscopeBallScreen(),
    ),
    GoRoute(path: '/compass', builder: (_, _) => const CompassScreen()),
    // Esta ruta también es el destino de los deep links.
    GoRoute(
      path: '/pokemons',
      builder: (_, _) => const PokemonsScreen(),
      routes: [
        GoRoute(
          path: ':id',
          builder: (_, state) =>
              PokemonScreen(pokemonId: state.pathParameters['id']!),
        ),
      ],
    ),
    GoRoute(
      path: '/db-pokemons',
      builder: (_, _) => const BackgroundPokemonsScreen(),
    ),
    GoRoute(path: '/biometrics', builder: (_, _) => const BiometricsScreen()),
    GoRoute(path: '/location', builder: (_, _) => const LocationScreen()),
    GoRoute(path: '/maps', builder: (_, _) => const MapScreen()),
    GoRoute(
      path: '/controlled-map',
      builder: (_, _) => const ControlledMapScreen(),
    ),
    GoRoute(path: '/badge', builder: (_, _) => const BadgeScreen()),
    GoRoute(
      path: '/ad-fullscreen',
      builder: (_, _) => const InterstitialAdScreen(),
    ),
    GoRoute(path: '/ad-rewarded', builder: (_, _) => const RewardedAdScreen()),
  ],
);
