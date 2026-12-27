import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/phone_painter.dart';
import '../../../core/graphics/svg_path.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/bottom_panel.dart';
import '../../../core/widgets/fill_or_scroll.dart';
import 'permissions_provider.dart';

/// Muestra [child] si hay permiso; si no, explica para qué se necesita.
class PermissionGate extends ConsumerWidget {
  const PermissionGate({
    super.key,
    required this.permission,
    required this.title,
    required this.reason,
    required this.action,
    required this.child,
  });

  final AppPermission permission;
  final String title;
  final String reason;
  final String action;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(permissionsProvider).isGranted(permission)) return child;
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.sky,
      body: FillOrScroll(
        child: Column(
          children: [
            Expanded(
              child: ShrinkableArt(
                minHeight: 200,
                child: ClipRect(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _SignalPainter(colors.part),
                        ),
                      ),
                      const Positioned.fill(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minWidth: 0,
                          maxWidth: double.infinity,
                          minHeight: 0,
                          maxHeight: double.infinity,
                          child: Padding(
                            padding: EdgeInsets.only(top: 126),
                            child: CustomPaint(
                              size: PhonePainter.size,
                              painter: PhonePainter(colorOf: _partColor),
                            ),
                          ),
                        ),
                      ),
                      const SafeArea(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: BackButton(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            BottomPanel(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: serif(38)),
                  const SizedBox(height: 14),
                  Text(
                    reason,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => ref
                        .read(permissionsProvider.notifier)
                        .request(permission),
                    child: Text(action),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => Navigator.maybePop(context),
                    child: const Text('Ahora no'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _partColor(PhonePart part) =>
      part == PhonePart.gps ? AppColors.red : const Color(0xFF6D8B9B);
}

/// Ondas que salen de la antena.
class _SignalPainter extends CustomPainter {
  const _SignalPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final antenna = Offset(size.width / 2, 150);
    for (final radius in const [80.0, 130.0, 185.0]) {
      canvas.drawCircle(antenna, radius, stroke(color, 3));
    }
  }

  @override
  bool shouldRepaint(_SignalPainter oldDelegate) => color != oldDelegate.color;
}
