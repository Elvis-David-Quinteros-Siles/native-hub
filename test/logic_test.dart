import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_hub/core/database/database.dart';
import 'package:native_hub/features/app_update/app_update.dart';
import 'package:native_hub/features/native/pokemons/data/pokemons_repository.dart';
import 'package:native_hub/features/native/sensors/compass_screen.dart';
import 'package:native_hub/features/notes/notes_filter.dart';
import 'package:native_hub/features/riverpod_lab/providers/lab_providers.dart';

void main() {
  test('solo avisa de versiones más nuevas y del sitio propio', () {
    const base = 'https://storage.edqs.online/portfolio-media/apps';

    final update = newerVersion('$base/native-hub-0.1.0-10.apk', 9);
    expect(update?.version, '0.1.0-10');
    expect(update?.url.toString(), '$base/native-hub-0.1.0-10.apk');

    expect(newerVersion('$base/native-hub-0.1.0-9.apk', 9), isNull);
    expect(newerVersion('$base/native-hub-0.1.0-4.apk', 9), isNull);
    expect(newerVersion('$base/mis-metas-0.2.0-12.apk', 9), isNull);
    expect(
      newerVersion('https://otro.com/apps/native-hub-0.1.0-10.apk', 9),
      isNull,
    );
    expect(newerVersion('', 9), isNull);
  });

  test('la brújula cruza el norte por el camino corto', () {
    expect(nextCompassTurns(0, 350, 10), closeTo(20 / 360, 1e-9));
    expect(nextCompassTurns(0, 10, 350), closeTo(-20 / 360, 1e-9));
    expect(nextCompassTurns(1, 90, 180), closeTo(1.25, 1e-9));
  });

  test('la brújula nombra el rumbo más cercano', () {
    expect(cardinalName(0), 'Norte');
    expect(cardinalName(47), 'Noreste');
    expect(cardinalName(350), 'Norte');
    expect(cardinalName(270), 'Oeste');
  });

  test('el rumbo fijado indica hacia dónde girar', () {
    expect(courseHint(90, null), isNot(contains('°')));
    expect(courseHint(90, 90), 'Vas en el rumbo fijado');
    expect(courseHint(80, 90), 'Gira 10° a la derecha');
    expect(courseHint(5, 355), 'Gira 10° a la izquierda');
  });

  test('buscar notas ignora mayúsculas y tildes', () {
    Note note(int id, String title, String body) => Note(
      id: id,
      title: title,
      body: body,
      isImportant: false,
      createdAt: DateTime(2026),
    );
    final notes = [
      note(1, 'Compras', 'Pan y CAFÉ'),
      note(2, 'Médico', 'Pedir cita'),
    ];

    expect(filterNotes(notes, ' cafe ').single.id, 1);
    expect(filterNotes(notes, 'MEDICO').single.id, 2);
    expect(filterNotes(notes, ''), notes);
    expect(filterNotes(notes, 'avión'), isEmpty);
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
