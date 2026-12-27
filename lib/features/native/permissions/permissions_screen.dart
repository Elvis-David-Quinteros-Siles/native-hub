import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../ads/ads_providers.dart';
import 'permissions_provider.dart';

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showAds = ref.watch(showAdsProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text('Permisos', style: serif(44)),
            const SizedBox(height: 8),
            Text(
              'Se piden solo cuando hacen falta. '
              'Puedes cambiarlos cuando quieras.',
              style: TextStyle(
                fontSize: 16,
                height: 1.45,
                color: context.colors.muted,
              ),
            ),
            const SizedBox(height: 20),
            Text('Hacen funcionar algo', style: serif(26)),
            const _PermissionRow(AppPermission.location, route: '/map'),
            const _PermissionRow(
              AppPermission.notifications,
              route: '/badge',
              isLast: true,
            ),
            const SizedBox(height: 20),
            Text('Solo para probar', style: serif(26)),
            const _PermissionRow(AppPermission.camera),
            const _PermissionRow(AppPermission.photos),
            const _PermissionRow(AppPermission.sensors),
            _Row(
              title: 'Anuncios de prueba',
              subtitle: showAds ? 'Toca para verlos' : 'Apagados al instalar',
              onTap: showAds ? () => context.push('/ads') : null,
              isLast: true,
              trailing: Switch(
                value: showAds,
                onChanged: (_) => ref.read(showAdsProvider.notifier).toggle(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends ConsumerWidget {
  const _PermissionRow(this.permission, {this.route, this.isLast = false});

  final AppPermission permission;

  /// Función que usa el permiso, si la hay.
  final String? route;
  final bool isLast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final granted = ref.watch(permissionsProvider).isGranted(permission);
    final route = this.route;

    return _Row(
      title: permission.label,
      subtitle: permission.purpose,
      isLast: isLast,
      onTap: route == null ? null : () => context.push(route),
      trailing: granted
          ? Text(
              'Permitido',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: context.colors.positive,
              ),
            )
          : OutlinedButton(
              onPressed: () =>
                  ref.read(permissionsProvider.notifier).request(permission),
              child: Text(
                'Permitir',
                semanticsLabel: 'Permitir ${permission.label}',
              ),
            ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.isLast,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: colors.line)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              subtitle,
                              style: TextStyle(color: colors.muted),
                            ),
                          ],
                        ),
                      ),
                      if (onTap != null)
                        Icon(Icons.chevron_right, color: colors.muted),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}
