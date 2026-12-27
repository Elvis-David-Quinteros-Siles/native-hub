import 'package:drift/drift.dart';

import '../../../features/native/pokemons/domain/pokemon.dart';
import '../database.dart';

part 'pokemons_dao.g.dart';

@DriftAccessor(tables: [Pokemons])
class PokemonsDao extends DatabaseAccessor<AppDatabase>
    with _$PokemonsDaoMixin {
  PokemonsDao(super.attachedDatabase);

  Stream<List<Pokemon>> watchPokemons() {
    return (select(pokemons)..orderBy([(p) => OrderingTerm.asc(p.id)])).watch();
  }

  Future<int> pokemonCount() => pokemons.count().getSingle();

  Future<void> insertPokemon(Pokemon pokemon) {
    return into(pokemons).insertOnConflictUpdate(
      PokemonsCompanion.insert(
        id: Value(pokemon.id),
        name: pokemon.name,
        spriteFront: pokemon.spriteFront,
      ),
    );
  }

  /// Avisa a los streams de cambios hechos por la tarea en segundo plano,
  /// que escribe desde otra conexión.
  void refresh() => attachedDatabase.markTablesUpdated({pokemons});
}
