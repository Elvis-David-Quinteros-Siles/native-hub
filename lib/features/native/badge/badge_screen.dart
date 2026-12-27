import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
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
      appBar: AppBar(title: const Text('Número en el icono')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('$count', style: serif(220, height: 1)),
                ),
              ),
              Text(
                !isSupported
                    ? 'Tu pantalla de inicio no muestra números en los iconos.'
                    : canNotify
                    ? 'Sal al inicio y mira el icono de Native Hub.'
                    : 'Para verlo en el icono, permite las notificaciones.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  color: context.colors.muted,
                ),
              ),
              if (isSupported && !canNotify)
                TextButton(
                  onPressed: () => ref
                      .read(permissionsProvider.notifier)
                      .request(AppPermission.notifications),
                  child: const Text('Permitir notificaciones'),
                ),
              const SizedBox(height: 24),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: count == 0
                          ? null
                          : ref.read(badgeCounterProvider.notifier).clear,
                      child: const Text('Borrar'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: ref
                          .read(badgeCounterProvider.notifier)
                          .increment,
                      child: const Text('Sumar uno'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
