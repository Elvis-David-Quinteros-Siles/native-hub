import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/widgets/async_body.dart';
import '../providers/pokemons_providers.dart';
import 'pokemon_sprite.dart';

/// Dominio de los deep links; debe coincidir con el de AndroidManifest.xml.
const deepLinkHost = 'edqs.online';

class PokemonScreen extends ConsumerWidget {
  const PokemonScreen({super.key, required this.pokemonId});

  final String pokemonId;

  Future<void> _share(BuildContext context, int id) async {
    // El iPad necesita saber desde dónde se abre el menú de compartir.
    final box = context.findRenderObject() as RenderBox?;

    await SharePlus.instance.share(
      ShareParams(
        text: 'https://$deepLinkHost/pokemons/$id/',
        subject: 'Mira este pokémon',
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pokemonAsync = ref.watch(pokemonProvider(pokemonId));
    final pokemon = pokemonAsync.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(pokemon?.name ?? 'Pokémon $pokemonId'),
        actions: [
          if (pokemon != null)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Compartir',
                onPressed: () => _share(context, pokemon.id),
                icon: const Icon(Icons.share_outlined),
              ),
            ),
        ],
      ),
      body: AsyncBody(
        value: pokemonAsync,
        builder: (pokemon) =>
            Center(child: PokemonSprite(url: pokemon.spriteFront, size: 150)),
      ),
    );
  }
}
