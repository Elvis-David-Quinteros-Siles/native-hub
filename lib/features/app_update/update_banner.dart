import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import 'app_update.dart';

/// Franja que ofrece la versión nueva; no ocupa espacio si no la hay.
class UpdateBanner extends ConsumerWidget {
  const UpdateBanner({super.key});

  Future<void> _download(BuildContext context, Uri url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint('No se pudo abrir la descarga: $error');
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la descarga')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final update = ref.watch(appUpdateProvider).value;
    if (update == null) return const SizedBox.shrink();

    final colors = context.colors;
    final button = TextButton(
      style: TextButton.styleFrom(foregroundColor: colors.accent),
      onPressed: () => _download(context, update.url),
      child: const Text('Descargar'),
    );
    // Con letra grande el botón pasa a su propia línea.
    final isStacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hay una versión nueva: ${update.version}',
                      style: const TextStyle(height: 1.3),
                    ),
                  ),
                  if (!isStacked) button,
                  IconButton(
                    tooltip: 'Cerrar aviso',
                    icon: const Icon(Icons.close),
                    onPressed: ref.read(appUpdateProvider.notifier).dismiss,
                  ),
                ],
              ),
              if (isStacked) button,
            ],
          ),
        ),
      ),
    );
  }
}
