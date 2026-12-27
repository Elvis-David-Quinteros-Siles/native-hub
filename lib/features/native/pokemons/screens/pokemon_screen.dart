import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/format.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_body.dart';
import '../domain/pokemon.dart';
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

    return pokemonAsync.when(
      data: (pokemon) => Scaffold(
        backgroundColor: pokemonColor(pokemon.id),
        appBar: AppBar(
          foregroundColor: Colors.white,
          systemOverlayStyle: AppTheme.overlay(Brightness.dark),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'N.º ${pokemon.id}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    capitalize(pokemon.name),
                    style: serif(64, color: Colors.white),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: PokemonSprite(url: pokemon.spriteFront, size: 300),
                  ),
                ),
                Builder(
                  builder: (context) => FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.light.ink,
                      minimumSize: const Size.fromHeight(58),
                    ),
                    onPressed: () => _share(context, pokemon.id),
                    child: const Text('Compartir'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      error: (_, _) => _statusScaffold(ref, pokemonAsync),
      loading: () => _statusScaffold(ref, pokemonAsync),
    );
  }

  Widget _statusScaffold(WidgetRef ref, AsyncValue<Pokemon> value) => Scaffold(
    appBar: AppBar(title: Text('Pokémon $pokemonId')),
    body: AsyncBody(
      value: value,
      builder: (_) => const SizedBox(),
      onRetry: () => ref.invalidate(pokemonProvider(pokemonId)),
    ),
  );
}
