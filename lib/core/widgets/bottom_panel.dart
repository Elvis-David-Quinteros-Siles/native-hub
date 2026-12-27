import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Panel redondeado pegado al borde inferior de una pantalla.
class BottomPanel extends StatelessWidget {
  const BottomPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
