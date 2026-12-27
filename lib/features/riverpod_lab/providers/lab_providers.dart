import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:random_name_generator/random_name_generator.dart';
import 'package:uuid/uuid.dart';

import '../../native/pokemons/providers/pokemons_providers.dart';

String _randomName() => RandomNames(Zone.spain).fullName();

// --- 1. Provider simple

final randomNameProvider = Provider.autoDispose<String>((ref) => _randomName());

// --- 2. FutureProvider que depende de otro estado

class LabPokemonIdNotifier extends Notifier<int> {
  @override
  int build() => 1;

  void next() => state++;

  void previous() {
    if (state > 1) state--;
  }
}

final labPokemonIdProvider = NotifierProvider<LabPokemonIdNotifier, int>(
  LabPokemonIdNotifier.new,
);

final labPokemonNameProvider = FutureProvider.autoDispose<String>((ref) async {
  final id = ref.watch(labPokemonIdProvider);
  final pokemon = await ref.watch(pokemonsRepositoryProvider).getPokemon('$id');
  return pokemon.name;
});

// --- 3. StreamProvider

final namesStreamProvider = StreamProvider.autoDispose<String>(
  (ref) => Stream.periodic(const Duration(seconds: 2), (_) => _randomName()),
);

// --- 4. NotifierProvider (reemplaza a StateNotifierProvider)

class Guest {
  const Guest({required this.id, required this.name, this.confirmedAt});

  final String id;
  final String name;
  final DateTime? confirmedAt;

  bool get confirmed => confirmedAt != null;
}

class GuestsNotifier extends Notifier<List<Guest>> {
  static const _uuid = Uuid();

  @override
  List<Guest> build() => [
    _newGuest(),
    _newGuest(),
    _newGuest(confirmedAt: DateTime.now()),
    _newGuest(),
  ];

  Guest _newGuest({DateTime? confirmedAt}) =>
      Guest(id: _uuid.v4(), name: _randomName(), confirmedAt: confirmedAt);

  void add() => state = [...state, _newGuest()];

  void toggle(String id) {
    state = [
      for (final guest in state)
        if (guest.id == id)
          Guest(
            id: guest.id,
            name: guest.name,
            confirmedAt: guest.confirmed ? null : DateTime.now(),
          )
        else
          guest,
    ];
  }
}

final guestsProvider = NotifierProvider<GuestsNotifier, List<Guest>>(
  GuestsNotifier.new,
);
