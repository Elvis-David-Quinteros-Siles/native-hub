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
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 200) {
            ref.read(pokemonListCountProvider.notifier).loadMore();
          }
          return false;
        },
        child: CustomScrollView(
          slivers: [
            const SliverAppBar(title: Text('Pokémons'), floating: true),
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              itemCount: count,
              itemBuilder: (context, index) {
                final id = index + 1;

                return InkWell(
                  onTap: () => context.push('/pokemons/$id'),
                  child: PokemonSprite(
                    url:
                        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
