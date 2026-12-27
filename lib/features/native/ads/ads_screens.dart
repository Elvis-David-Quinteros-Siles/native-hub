import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_body.dart';
import 'ads_providers.dart';

const _adsDisabled = 'Los anuncios están desactivados en Permisos';

class InterstitialAdScreen extends ConsumerWidget {
  const InterstitialAdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(interstitialAdProvider, (_, next) => next.value?.show());

    return Scaffold(
      appBar: AppBar(title: const Text('Anuncio a pantalla completa')),
      body: AsyncBody(
        value: ref.watch(interstitialAdProvider),
        builder: (ad) => Center(
          child: Text(
            ad == null
                ? _adsDisabled
                : 'Ya puedes regresar o ver esta pantalla',
          ),
        ),
      ),
    );
  }
}

class RewardedAdScreen extends ConsumerWidget {
  const RewardedAdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(adPointsProvider);

    ref.listen(rewardedAdProvider, (_, next) {
      next.value?.show(
        onUserEarnedReward: (_, _) =>
            ref.read(adPointsProvider.notifier).add(10),
      );
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Anuncio con recompensa')),
      body: AsyncBody(
        value: ref.watch(rewardedAdProvider),
        builder: (ad) => Center(
          child: Text(ad == null ? _adsDisabled : 'Puntos actuales: $points'),
        ),
      ),
    );
  }
}
