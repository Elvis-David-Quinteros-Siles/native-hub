import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_hub/features/native/pokemons/data/pokemons_repository.dart';
import 'package:native_hub/features/native/sensors/compass_screen.dart';
import 'package:native_hub/features/riverpod_lab/providers/lab_providers.dart';

void main() {
  test('la brújula cruza el norte por el camino corto', () {
    expect(nextCompassTurns(0, 350, 10), closeTo(20 / 360, 1e-9));
    expect(nextCompassTurns(0, 10, 350), closeTo(-20 / 360, 1e-9));
    expect(nextCompassTurns(1, 90, 180), closeTo(1.25, 1e-9));
  });

  test('un pokémon sin imagen no rompe la lectura', () {
    final pokemon = PokemonsRepository.pokemonFromJson({
      'id': 7,
      'name': 'squirtle',
      'sprites': {'front_default': null},
    });

    expect(pokemon.name, 'squirtle');
    expect(pokemon.spriteFront, isEmpty);
  });

  test('un invitado se confirma y se desconfirma', () {
    final container = ProviderContainer.test();
    final notifier = container.read(guestsProvider.notifier);
    final id = container.read(guestsProvider).first.id;

    notifier.toggle(id);
    expect(container.read(guestsProvider).first.confirmed, isTrue);
    notifier.toggle(id);
    expect(container.read(guestsProvider).first.confirmed, isFalse);
  });

  test('el id del laboratorio no baja de 1', () {
    final container = ProviderContainer.test();
    container.read(labPokemonIdProvider.notifier).previous();
    expect(container.read(labPokemonIdProvider), 1);
  });
}
