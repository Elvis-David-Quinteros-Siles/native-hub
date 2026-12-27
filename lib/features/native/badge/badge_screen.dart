import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../permissions/permissions_provider.dart';

class BadgeCounterNotifier extends Notifier<int> {
  @override
  int build() => 0;

  Future<void> increment() => _update(state + 1);

  Future<void> clear() => _update(0);

  Future<void> _update(int count) async {
    state = count;
    if (await AppBadgePlus.isSupported()) await AppBadgePlus.updateBadge(count);
  }
}

final badgeCounterProvider = NotifierProvider<BadgeCounterNotifier, int>(
  BadgeCounterNotifier.new,
);

final badgeSupportedProvider = FutureProvider.autoDispose<bool>(
  (ref) => AppBadgePlus.isSupported(),
);

class BadgeScreen extends ConsumerWidget {
  const BadgeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(badgeCounterProvider);
    final isSupported = ref.watch(badgeSupportedProvider).value ?? true;
    final canNotify = ref
        .watch(permissionsProvider)
        .isGranted(AppPermission.notifications);

    return Scaffold(
      appBar: AppBar(title: const Text('Badge')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              label: Text('$count'),
              child: Text('$count', style: const TextStyle(fontSize: 150)),
            ),
            FilledButton.tonal(
              onPressed: ref.read(badgeCounterProvider.notifier).clear,
              child: const Text('Borrar badge'),
            ),
            if (!isSupported)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Tu launcher no admite badges'),
              )
            else if (!canNotify)
              TextButton(
                onPressed: () => ref
                    .read(permissionsProvider.notifier)
                    .request(AppPermission.notifications),
                child: const Text('Permitir notificaciones para ver el badge'),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: ref.read(badgeCounterProvider.notifier).increment,
        child: const Icon(Icons.plus_one),
      ),
    );
  }
}
