import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/svg_path.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/fill_or_scroll.dart';
import 'biometrics_provider.dart';

class BiometricsScreen extends ConsumerWidget {
  const BiometricsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(biometricsProvider);
    final available = ref.watch(canCheckBiometricsProvider).value ?? true;
    final authenticate = ref.read(biometricsProvider.notifier).authenticate;

    final isOk = auth.status == AuthStatus.authenticated;
    final isBusy = auth.status == AuthStatus.authenticating;
    final title = switch (auth.status) {
      AuthStatus.authenticated => 'Sí, eres tú',
      AuthStatus.authenticating => 'Comprobando…',
      AuthStatus.notAuthenticated => '¿Eres tú?',
    };
    final text = switch (auth) {
      (status: AuthStatus.authenticated, message: _) =>
        'El teléfono te reconoció. La app solo recibió un sí.',
      (status: _, :final message) when message.isNotEmpty => message,
      _ when !available => 'Este teléfono usará tu PIN o patrón.',
      _ => 'Usa tu huella, tu rostro o tu PIN.',
    };

    return Theme(
      data: AppTheme.dark,
      child: Builder(
        builder: (context) {
          final colors = context.colors;

          return Scaffold(
            appBar: AppBar(title: const Text('Huella')),
            body: SafeArea(
              child: FillOrScroll(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ShrinkableArt(
                          minHeight: 200,
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 330),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: GestureDetector(
                                  // El botón de abajo ya hace lo mismo.
                                  excludeFromSemantics: true,
                                  onTap: isBusy ? null : authenticate,
                                  child: CustomPaint(
                                    painter: _FingerprintPainter(
                                      disc: isOk
                                          ? AppColors.ice
                                          : colors.surface,
                                      ridges: isOk
                                          ? colors.ground
                                          : colors.accent,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        liveRegion: true,
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: serif(44),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              text,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.45,
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.ink,
                          foregroundColor: colors.ground,
                          minimumSize: const Size.fromHeight(58),
                        ),
                        onPressed: isBusy ? null : authenticate,
                        child: Text(isOk ? 'Probar otra vez' : 'Autenticar'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Huella en un lienzo de 330 × 330.
class _FingerprintPainter extends CustomPainter {
  const _FingerprintPainter({required this.disc, required this.ridges});

  final Color disc;
  final Color ridges;

  static final _path = svgPath(
    'M110 175v-30a55 55 0 0 1 110 0v46c0 18-3 34-9 50'
    'M132 221c4-12 5-26 5-42v-32a28 28 0 0 1 56 0v44c0 22-4 42-12 60'
    'M164 145v44c0 24-5 46-15 64M84 195v-50a81 81 0 0 1 134-61'
    'M236 109c7 11 10 24 10 38v40c0 12-1 22-3 32M106 235c3-9 4-18 4-28',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 330)
      ..drawCircle(const Offset(165, 165), 160, fill(disc))
      ..drawPath(_path, stroke(ridges, 11));
  }

  @override
  bool shouldRepaint(_FingerprintPainter oldDelegate) =>
      disc != oldDelegate.disc || ridges != oldDelegate.ridges;
}
