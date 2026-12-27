import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ads_providers.dart';
import 'permissions_provider.dart';

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Permisos')),
      body: ListView(
        children: [
          for (final permission in AppPermission.values)
            CheckboxListTile(
              value: permissions.isGranted(permission),
              title: Text(permission.label),
              subtitle: Text(permissions.statusOf(permission).name),
              onChanged: (_) =>
                  ref.read(permissionsProvider.notifier).request(permission),
            ),
          const Divider(),
          CheckboxListTile(
            value: ref.watch(showAdsProvider),
            title: const Text('Mostrar anuncios'),
            subtitle: const Text('Muestra u oculta los anuncios de prueba'),
            onChanged: (_) => ref.read(showAdsProvider.notifier).toggle(),
          ),
        ],
      ),
    );
  }
}
