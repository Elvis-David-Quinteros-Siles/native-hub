// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemons_dao.dart';

// ignore_for_file: type=lint
mixin _$PokemonsDaoMixin on DatabaseAccessor<AppDatabase> {
  $PokemonsTable get pokemons => attachedDatabase.pokemons;
  PokemonsDaoManager get managers => PokemonsDaoManager(this);
}

class PokemonsDaoManager {
  final _$PokemonsDaoMixin _db;
  PokemonsDaoManager(this._db);
  $$PokemonsTableTableManager get pokemons =>
      $$PokemonsTableTableManager(_db.attachedDatabase, _db.pokemons);
}
