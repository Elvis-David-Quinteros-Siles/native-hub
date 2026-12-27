import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import '../../../../core/plugins/app_preferences.dart';
import '../../../../core/providers/database_provider.dart';
import '../data/background_tasks.dart';
import '../data/pokemons_repository.dart';
import '../domain/pokemon.dart';

final pokemonsRepositoryProvider = Provider<PokemonsRepository>(
  (ref) => PokemonsRepository(),
);

final pokemonProvider = FutureProvider.autoDispose.family<Pokemon, String>(
  (ref, id) => ref.watch(pokemonsRepositoryProvider).getPokemon(id),
);

/// Pokémons guardados por las tareas en segundo plano.
final savedPokemonsProvider = StreamProvider.autoDispose<List<Pokemon>>(
  (ref) => ref.watch(appDatabaseProvider).pokemonsDao.watchPokemons(),
);

/// Cantidad de pokémons visibles en el listado con scroll infinito.
class PokemonListCountNotifier extends Notifier<int> {
  static const pageSize = 30;
  static const maxCount = 420;

  @override
  int build() => pageSize;

  void loadMore() {
    if (state < maxCount) state += pageSize;
  }
}

final pokemonListCountProvider =
    NotifierProvider<PokemonListCountNotifier, int>(
      PokemonListCountNotifier.new,
    );

/// Indica si la descarga periódica está activa.
class PeriodicFetchNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    return await AppPreferences.getBool(fetchPokemonPeriodicTask) ?? false;
  }

  Future<void> toggle() async {
    final activate = !(await future);

    if (activate) {
      await Workmanager().registerPeriodicTask(
        fetchPokemonPeriodicTask,
        fetchPokemonPeriodicTask,
        frequency: const Duration(minutes: 15), // Mínimo que permite Android.
        constraints: Constraints(networkType: NetworkType.connected),
      );
    } else {
      await Workmanager().cancelByUniqueName(fetchPokemonPeriodicTask);
    }

    await AppPreferences.setBool(fetchPokemonPeriodicTask, activate);
    if (ref.mounted) state = AsyncData(activate);
  }
}

final periodicFetchProvider =
    AsyncNotifierProvider<PeriodicFetchNotifier, bool>(
      PeriodicFetchNotifier.new,
    );
