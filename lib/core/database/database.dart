import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/native/pokemons/domain/pokemon.dart';
import 'daos/notes_dao.dart';
import 'daos/pokemons_dao.dart';

part 'database.g.dart';

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 50)();
  TextColumn get body => text().named('content')();
  BoolColumn get isImportant => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@UseRowClass(Pokemon)
class Pokemons extends Table {
  /// Id de la PokeAPI: evita guardar dos veces el mismo pokémon.
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get spriteFront => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Notes, Pokemons], daos: [NotesDao, PokemonsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'native_hub',
      native: DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
        // La tarea en segundo plano abre su propia conexión desde otro motor
        // de Flutter: WAL y busy_timeout evitan errores "database is locked".
        setup: (db) {
          db.execute('PRAGMA journal_mode = WAL;');
          db.execute('PRAGMA busy_timeout = 5000;');
        },
      ),
    );
  }
}
