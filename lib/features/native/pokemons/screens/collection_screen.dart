import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:workmanager/workmanager.dart';

import '../../../../core/format.dart';
import '../../../../core/providers/database_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/async_body.dart';
import '../data/background_tasks.dart';
import '../domain/pokemon.dart';
import '../providers/pokemons_providers.dart';
import 'pokemon_sprite.dart';

/// Pokémons que descargan las tareas en segundo plano.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: AsyncBody(
        value: ref.watch(savedPokemonsProvider),
        builder: (pokemons) => RefreshIndicator(
          onRefresh: () async =>
              ref.read(appDatabaseProvider).pokemonsDao.refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _Hero(latest: pokemons.lastOrNull)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: _Controls(count: pokemons.length),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  14,
                  8,
                  14,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 100,
                    mainAxisExtent: 98,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: pokemons.length + 1,
                  // Primero el hueco del próximo; luego, del último al primero.
                  itemBuilder: (_, index) => index == 0
                      ? _NextSlot(number: pokemons.length + 1)
                      : _SavedPokemon(pokemons[pokemons.length - index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.latest});

  final Pokemon? latest;

  @override
  Widget build(BuildContext context) {
    final latest = this.latest;
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        height: 270 + top,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: latest == null
              ? const Color(0xFF24485A)
              : pokemonColor(latest.id),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(32),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -50,
              top: top - 6,
              child: Container(
                width: 280,
                height: 280,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0x33FFFFFF),
                ),
                child: PokemonSprite(url: latest?.spriteFront ?? '', size: 210),
              ),
            ),
            Positioned(
              left: 8,
              top: top + 8,
              child: const BackButton(color: Colors.white),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 22,
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: Colors.white),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      latest == null ? 'Tu colección' : 'El último en llegar',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      latest == null ? 'Aún vacía' : capitalize(latest.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: serif(56, color: Colors.white, height: 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends ConsumerStatefulWidget {
  const _Controls({required this.count});

  final int count;

  @override
  ConsumerState<_Controls> createState() => _ControlsState();
}

class _ControlsState extends ConsumerState<_Controls> {
  bool _fetching = false;

  void _showError(Object error) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(error))));

  Future<void> _togglePeriodic() async {
    try {
      await ref.read(periodicFetchProvider.notifier).toggle();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  /// La tarea corre fuera de la app, así que se consulta la base hasta que
  /// aparece el pokémon nuevo.
  Future<void> _fetchOne() async {
    final before = widget.count;
    setState(() => _fetching = true);

    try {
      await Workmanager().registerOneOffTask(
        fetchPokemonTask,
        fetchPokemonTask,
      );
      for (var i = 0; i < 15 && mounted && widget.count == before; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        if (mounted) ref.read(appDatabaseProvider).pokemonsDao.refresh();
      }
      if (mounted && widget.count == before) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Está tardando. Llegará cuando haya conexión.'),
          ),
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    }
    if (mounted) setState(() => _fetching = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isPeriodic = ref.watch(periodicFetchProvider).value ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Descargar en segundo plano',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Uno nuevo cada 15 minutos o más, con wifi o datos.',
                      style: TextStyle(height: 1.4, color: colors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(value: isPeriodic, onChanged: (_) => _togglePeriodic()),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: _fetching ? null : _fetchOne,
              child: Text(_fetching ? 'Trayendo uno…' : 'Traer uno ahora'),
            ),
            TextButton(
              onPressed: () => context.push('/pokemons'),
              child: const Text('Ver todos'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(plural(widget.count, 'guardado'), style: serif(28)),
        const SizedBox(height: 6),
      ],
    );
  }
}

class _SavedPokemon extends StatelessWidget {
  const _SavedPokemon(this.pokemon);

  final Pokemon pokemon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/pokemons/${pokemon.id}'),
      child: _Slot(
        label: capitalize(pokemon.name),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pokemonColor(pokemon.id),
        ),
        child: PokemonSprite(url: pokemon.spriteFront, size: 56),
      ),
    );
  }
}

class _NextSlot extends StatelessWidget {
  const _NextSlot({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final muted = context.colors.muted;

    return _Slot(
      label: 'N.º $number',
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: muted, width: 1.5),
      ),
      child: Icon(Icons.hourglass_empty, color: muted),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.label,
    required this.decoration,
    required this.child,
  });

  final String label;
  final Decoration decoration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 62,
          height: 62,
          alignment: Alignment.center,
          decoration: decoration,
          child: child,
        ),
        const SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.3),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
