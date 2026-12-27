import 'package:go_router/go_router.dart';
import 'package:quick_actions/quick_actions.dart';

/// Accesos directos al mantener pulsado el icono de la app.
abstract final class AppShortcuts {
  static const _routes = {
    'biometric': '/biometrics',
    'compass': '/compass',
    'pokemons': '/pokemons',
    'charmander': '/pokemons/4',
  };

  static Future<void> register(GoRouter router) async {
    const quickActions = QuickActions();

    await quickActions.initialize((type) {
      final route = _routes[type];
      if (route != null) router.push(route);
    });

    await quickActions.setShortcutItems(const [
      ShortcutItem(
        type: 'biometric',
        localizedTitle: 'Biometría',
        icon: 'finger',
      ),
      ShortcutItem(type: 'compass', localizedTitle: 'Brújula', icon: 'compass'),
      ShortcutItem(
        type: 'pokemons',
        localizedTitle: 'Pokémons',
        icon: 'pokemons',
      ),
      ShortcutItem(
        type: 'charmander',
        localizedTitle: 'Charmander',
        icon: 'charmander',
      ),
    ]);
  }
}
