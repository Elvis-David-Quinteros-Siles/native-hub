import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/lab_providers.dart';

/// Los cuatro tipos de provider, funcionando a la vez.
class LabScreen extends ConsumerWidget {
  const LabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pokemonId = ref.watch(labPokemonIdProvider);
    final pokemon = ref.read(labPokemonIdProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('Laboratorio', style: serif(44)),
            const SizedBox(height: 8),
            Text(
              'Cuatro formas de mover datos con Riverpod. Tócalas.',
              style: TextStyle(
                fontSize: 16,
                height: 1.45,
                color: context.colors.muted,
              ),
            ),
            const SizedBox(height: 6),
            _Experiment(
              name: 'Provider',
              description: 'Crea un valor y lo recuerda',
              value: ref.watch(randomNameProvider),
              actions: [
                OutlinedButton(
                  onPressed: () => ref.invalidate(randomNameProvider),
                  child: const Text('Otro'),
                ),
              ],
            ),
            _Experiment(
              name: 'FutureProvider',
              description: 'Espera una respuesta de internet',
              value: ref
                  .watch(labPokemonNameProvider)
                  .when(
                    skipLoadingOnReload: true,
                    data: (name) => name,
                    error: (_, _) => 'Sin conexión',
                    loading: () => 'Esperando…',
                  ),
              actions: [
                IconButton(
                  tooltip: 'Anterior',
                  onPressed: pokemonId > 1 ? pokemon.previous : null,
                  icon: const Icon(Icons.arrow_back),
                ),
                OutlinedButton(
                  onPressed: pokemon.next,
                  child: const Text('Siguiente'),
                ),
              ],
            ),
            _Experiment(
              name: 'StreamProvider',
              description: 'Cambia solo cada 2 segundos',
              value: ref.watch(namesStreamProvider).value ?? 'Esperando…',
            ),
            _Experiment(
              name: 'NotifierProvider',
              description: 'Guarda reglas propias',
              value: plural(ref.watch(guestsProvider).length, 'invitado'),
              isLast: true,
              actions: [
                TextButton(
                  onPressed: () => context.push('/lab/guests'),
                  child: const Text('Ver'),
                ),
                OutlinedButton(
                  onPressed: ref.read(guestsProvider.notifier).add,
                  child: const Text('Sumar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Experiment extends StatelessWidget {
  const _Experiment({
    required this.name,
    required this.description,
    required this.value,
    this.actions = const [],
    this.isLast = false,
  });

  final String name;
  final String description;
  final String value;
  final List<Widget> actions;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              style: TextStyle(color: colors.muted),
              children: [
                TextSpan(
                  text: '$name. ',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
                TextSpan(text: description),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: serif(34),
                  ),
                ),
                const SizedBox(width: 8),
                ...actions,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GuestsScreen extends ConsumerWidget {
  const GuestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guests = ref.watch(guestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Invitados')),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 96),
        itemCount: guests.length,
        itemBuilder: (context, index) {
          final guest = guests[index];

          return SwitchListTile(
            title: Text(
              guest.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(guest.confirmed ? 'Confirmado' : 'Sin confirmar'),
            value: guest.confirmed,
            onChanged: (_) =>
                ref.read(guestsProvider.notifier).toggle(guest.id),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: ref.read(guestsProvider.notifier).add,
        icon: const Icon(Icons.add),
        label: const Text('Sumar'),
      ),
    );
  }
}
