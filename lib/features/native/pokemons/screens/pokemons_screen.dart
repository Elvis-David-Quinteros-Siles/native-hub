import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/pokemons_providers.dart';
import 'pokemon_sprite.dart';

class PokemonsScreen extends ConsumerWidget {
  const PokemonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(pokemonListCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémons'),
        // Con un deep link no hay pantalla anterior a la que volver.
        leading: BackButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 200) {
            ref.read(pokemonListCountProvider.notifier).loadMore();
          }
          return false;
        },
        child: GridView.builder(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            20 + MediaQuery.paddingOf(context).bottom,
          ),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 130,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: count,
          itemBuilder: (context, index) {
            final id = index + 1;

            return Semantics(
              button: true,
              label: 'Pokémon número $id',
              child: Material(
                color: pokemonColor(id),
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/pokemons/$id'),
                  child: PokemonSprite(
                    url:
                        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
