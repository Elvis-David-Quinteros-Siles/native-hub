import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../../../core/database/database.dart';
import 'pokemons_repository.dart';

// En iOS estos identificadores deben coincidir con los de Info.plist
// (BGTaskSchedulerPermittedIdentifiers).
const fetchPokemonTask = 'online.edqs.nativehub.fetch-pokemon';
const fetchPokemonPeriodicTask = 'online.edqs.nativehub.fetch-pokemon-periodic';

/// Punto de entrada de las tareas en segundo plano. Corre en otro isolate,
/// sin acceso a los providers de la app.
@pragma('vm:entry-point')
void callbackDispatcher() {
  WidgetsFlutterBinding.ensureInitialized();

  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case fetchPokemonTask:
      case fetchPokemonPeriodicTask:
        final database = AppDatabase();
        try {
          await loadNextPokemon(database, PokemonsRepository());
        } catch (error) {
          debugPrint('Tarea $task fallida: $error');
          return false; // El sistema la reintentará más tarde.
        } finally {
          await database.close();
        }
    }
    return true;
  });
}

/// Descarga y guarda el siguiente pokémon que falta en la base de datos.
Future<void> loadNextPokemon(
  AppDatabase database,
  PokemonsRepository repository,
) async {
  final nextId = await database.pokemonsDao.pokemonCount() + 1;
  final pokemon = await repository.getPokemon('$nextId');
  await database.pokemonsDao.insertPokemon(pokemon);
}
