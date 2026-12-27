import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'biometrics_provider.dart';

class BiometricsScreen extends ConsumerWidget {
  const BiometricsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canCheck = ref.watch(canCheckBiometricsProvider);
    final auth = ref.watch(biometricsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Biometría')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.tonal(
              onPressed: ref.read(biometricsProvider.notifier).authenticate,
              child: const Text('Autenticar'),
            ),
            const SizedBox(height: 12),
            canCheck.when(
              data: (value) =>
                  Text('Biometría disponible: ${value ? 'sí' : 'no'}'),
              error: (error, _) => Text('Error: $error'),
              loading: () => const CircularProgressIndicator(),
            ),
            const SizedBox(height: 40),
            Text(
              auth.status.label,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(auth.message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
