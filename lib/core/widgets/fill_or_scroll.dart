import 'package:material_ui/material_ui.dart';

/// Ocupa toda la pantalla y, si el contenido no cabe (por ejemplo, con la
/// letra muy grande), permite desplazarse. [child] puede usar `Expanded`.
class FillOrScroll extends StatelessWidget {
  const FillOrScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
  );
}

/// Dibujo que se encoge con la pantalla, pero nunca por debajo de [minHeight].
class ShrinkableArt extends StatelessWidget {
  const ShrinkableArt({
    super.key,
    required this.minHeight,
    required this.child,
  });

  final double minHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    child: Stack(children: [Positioned.fill(child: child)]),
  );
}
