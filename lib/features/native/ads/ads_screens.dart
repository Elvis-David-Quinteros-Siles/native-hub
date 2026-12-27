import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/async_body.dart';
import 'ads_providers.dart';

const _adsDisabled = 'Los anuncios están apagados. Actívalos en Permisos.';

/// Los tres formatos de anuncio, con el banner al pie.
class AdsScreen extends ConsumerWidget {
  const AdsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(bannerAdProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Anuncios de prueba')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Son anuncios de muestra de Google. No generan dinero.',
            style: TextStyle(
              fontSize: 16,
              height: 1.45,
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => context.push('/ads/fullscreen'),
            child: const Text('Ver a pantalla completa'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => context.push('/ads/rewarded'),
            child: const Text('Ver con recompensa'),
          ),
        ],
      ),
      bottomNavigationBar: banner == null
          ? null
          : SafeArea(
              child: SizedBox(
                height: banner.size.height.toDouble(),
                child: Center(
                  child: SizedBox(
                    width: banner.size.width.toDouble(),
                    child: AdWidget(ad: banner),
                  ),
                ),
              ),
            ),
    );
  }
}

class InterstitialAdScreen extends ConsumerWidget {
  const InterstitialAdScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(interstitialAdProvider, (_, next) => next.value?.show());

    return Scaffold(
      appBar: AppBar(title: const Text('Pantalla completa')),
      body: AsyncBody(
        value: ref.watch(interstitialAdProvider),
        onRetry: () => ref.invalidate(interstitialAdProvider),
        builder: (ad) => MessageBody(
          message: ad == null ? _adsDisabled : 'Eso es todo. Ya puedes volver.',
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
      appBar: AppBar(title: const Text('Con recompensa')),
      body: AsyncBody(
        value: ref.watch(rewardedAdProvider),
        onRetry: () => ref.invalidate(rewardedAdProvider),
        builder: (ad) => MessageBody(
          message: ad == null ? _adsDisabled : 'Tienes $points puntos.',
        ),
      ),
    );
  }
}
