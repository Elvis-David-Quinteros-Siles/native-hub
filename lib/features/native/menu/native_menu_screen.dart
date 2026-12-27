import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ads_providers.dart';

typedef NativeMenuItem = ({String title, IconData icon, String route});

const nativeMenuItems = <NativeMenuItem>[
  (title: 'Giroscopio', icon: Icons.downloading, route: '/gyroscope'),
  (title: 'Acelerómetro', icon: Icons.speed, route: '/accelerometer'),
  (title: 'Magnetómetro', icon: Icons.explore_outlined, route: '/magnetometer'),
  (
    title: 'Pelota',
    icon: Icons.sports_baseball_outlined,
    route: '/gyroscope-ball',
  ),
  (title: 'Brújula', icon: Icons.explore, route: '/compass'),
  (title: 'Pokémons', icon: Icons.catching_pokemon, route: '/pokemons'),
  (title: 'Segundo plano', icon: Icons.storage_rounded, route: '/db-pokemons'),
  (title: 'Biometría', icon: Icons.fingerprint, route: '/biometrics'),
  (title: 'Ubicación', icon: Icons.pin_drop, route: '/location'),
  (title: 'Mapa', icon: Icons.map_outlined, route: '/maps'),
  (
    title: 'Mapa controlado',
    icon: Icons.gamepad_outlined,
    route: '/controlled-map',
  ),
  (title: 'Badge', icon: Icons.notification_important, route: '/badge'),
  (title: 'Anuncio', icon: Icons.ad_units_rounded, route: '/ad-fullscreen'),
  (title: 'Recompensa', icon: Icons.fort_sharp, route: '/ad-rewarded'),
];

class NativeMenuScreen extends ConsumerWidget {
  const NativeMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = ref.watch(bannerAdProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recursos nativos'),
        actions: [
          IconButton(
            tooltip: 'Permisos',
            onPressed: () => context.push('/permissions'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(20),
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        children: [for (final item in nativeMenuItems) _MenuCard(item: item)],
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

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.item});

  final NativeMenuItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.primaryContainer,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(item.route),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: colors.onPrimaryContainer, size: 36),
              const SizedBox(height: 8),
              Text(
                item.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.onPrimaryContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
