import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/menu_tile.dart';
import '../providers/lab_providers.dart';

class LabHomeScreen extends StatelessWidget {
  const LabHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laboratorio Riverpod')),
      body: ListView(
        children: const [
          MenuTile(
            title: 'Provider',
            subtitle: 'Un valor simple que se puede regenerar',
            location: '/lab/provider',
          ),
          MenuTile(
            title: 'Future Provider',
            subtitle: 'Un future que depende de otro estado',
            location: '/lab/future',
          ),
          MenuTile(
            title: 'Stream Provider',
            subtitle: 'Un nombre nuevo cada 2 segundos',
            location: '/lab/stream',
          ),
          MenuTile(
            title: 'Notifier Provider',
            subtitle: 'Estado personalizado (antes State Notifier)',
            location: '/lab/notifier',
          ),
        ],
      ),
    );
  }
}

class LabProviderScreen extends ConsumerWidget {
  const LabProviderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Provider')),
      body: Center(
        child: Text(
          ref.watch(randomNameProvider),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.invalidate(randomNameProvider),
        child: const Icon(Icons.refresh_rounded),
      ),
    );
  }
}

class LabFutureScreen extends ConsumerWidget {
  const LabFutureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(labPokemonIdProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text('Pokémon: ${ref.watch(labPokemonIdProvider)}'),
      ),
      body: AsyncBody(
        value: ref.watch(labPokemonNameProvider),
        builder: (name) => Center(
          child: Text(name, style: Theme.of(context).textTheme.headlineSmall),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'next',
            onPressed: notifier.next,
            child: const Icon(Icons.plus_one),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'previous',
            onPressed: notifier.previous,
            child: const Icon(Icons.exposure_minus_1_outlined),
          ),
        ],
      ),
    );
  }
}

class LabStreamScreen extends ConsumerWidget {
  const LabStreamScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stream Provider')),
      body: AsyncBody(
        value: ref.watch(namesStreamProvider),
        builder: (name) => Center(child: Text(name)),
      ),
    );
  }
}

class LabNotifierScreen extends ConsumerWidget {
  const LabNotifierScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guests = ref.watch(guestsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Lista de invitados')),
      body: ListView.builder(
        itemCount: guests.length,
        itemBuilder: (context, index) {
          final guest = guests[index];

          return SwitchListTile(
            title: Text(guest.name),
            subtitle: Text(guest.confirmed ? 'Confirmado' : 'Sin confirmar'),
            value: guest.confirmed,
            onChanged: (_) =>
                ref.read(guestsProvider.notifier).toggle(guest.id),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: ref.read(guestsProvider.notifier).add,
        child: const Icon(Icons.add),
      ),
    );
  }
}
