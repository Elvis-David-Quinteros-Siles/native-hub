import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_hub/core/database/database.dart';
import 'package:native_hub/features/native/pokemons/data/background_tasks.dart';
import 'package:native_hub/features/native/pokemons/domain/pokemon.dart';

import 'helpers.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  test('las notas importantes van primero', () async {
    final dao = database.notesDao;
    await dao.insertNote(
      NotesCompanion.insert(
        title: 'Importante',
        body: 'a',
        isImportant: const Value(true),
      ),
    );
    await dao.insertNote(NotesCompanion.insert(title: 'Normal', body: 'b'));

    final notes = await dao.watchAllNotes().first;
    expect(notes.map((n) => n.title), ['Importante', 'Normal']);
  });

  test('actualiza y borra una nota', () async {
    final dao = database.notesDao;
    final id = await dao.insertNote(
      NotesCompanion.insert(title: 'Antes', body: 'x'),
    );

    await dao.updateNote(
      (await dao.getNoteById(id)).copyWith(title: 'Después'),
    );
    expect((await dao.getNoteById(id)).title, 'Después');

    await dao.deleteNote(id);
    expect(await dao.watchAllNotes().first, isEmpty);
  });

  test('no duplica un pokémon ya guardado', () async {
    const pokemon = Pokemon(id: 1, name: 'bulbasaur', spriteFront: '');
    await database.pokemonsDao.insertPokemon(pokemon);
    await database.pokemonsDao.insertPokemon(pokemon);

    expect(await database.pokemonsDao.pokemonCount(), 1);
  });

  test('la tarea en segundo plano guarda el siguiente pokémon', () async {
    final repository = FakePokemonsRepository();
    await loadNextPokemon(database, repository);
    await loadNextPokemon(database, repository);

    final saved = await database.pokemonsDao.watchPokemons().first;
    expect(saved.map((p) => p.id), [1, 2]);
  });
}
