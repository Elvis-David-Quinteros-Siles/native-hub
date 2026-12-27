import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:workmanager/workmanager.dart';

import '../../../../core/providers/database_provider.dart';
import '../../../../core/widgets/async_body.dart';
import '../data/background_tasks.dart';
import '../providers/pokemons_providers.dart';
import 'pokemon_sprite.dart';

class BackgroundPokemonsScreen extends ConsumerWidget {
  const BackgroundPokemonsScreen({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
    String message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $error')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(periodicFetchProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Segundo plano'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () =>
                ref.read(appDatabaseProvider).pokemonsDao.refresh(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Descargar uno en 3 segundos',
            onPressed: () => _run(
              context,
              () => Workmanager().registerOneOffTask(
                fetchPokemonTask,
                fetchPokemonTask,
                initialDelay: const Duration(seconds: 3),
              ),
              'Descarga programada. Pulsa actualizar en unos segundos.',
            ),
            icon: const Icon(Icons.add_alarm_sharp),
          ),
        ],
      ),
      body: AsyncBody(
        value: ref.watch(savedPokemonsProvider),
        builder: (pokemons) => pokemons.isEmpty
            ? const Center(child: Text('Aún no hay pokémons guardados'))
            : GridView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 2,
                  mainAxisSpacing: 2,
                ),
                itemCount: pokemons.length,
                itemBuilder: (context, index) {
                  final pokemon = pokemons[index];

                  return Column(
                    children: [
                      Expanded(child: PokemonSprite(url: pokemon.spriteFront)),
                      Text(pokemon.name, overflow: TextOverflow.ellipsis),
                    ],
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _run(
          context,
          ref.read(periodicFetchProvider.notifier).toggle,
          isActive
              ? 'Descarga periódica desactivada'
              : 'Descarga periódica activada',
        ),
        icon: const Icon(Icons.av_timer),
        label: Text(
          isActive ? 'Desactivar fetch periódico' : 'Activar fetch periódico',
        ),
      ),
    );
  }
}
