import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/graphics/phone_painter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/bottom_panel.dart';
import '../../core/widgets/fill_or_scroll.dart';
import '../app_update/update_banner.dart';
import 'explore_providers.dart';

typedef _PartInfo = ({
  String name,
  String text,
  String action,
  String route,
  bool left,
  double y,
});

const _parts = <PhonePart, _PartInfo>{
  PhonePart.gps: (
    name: 'Mapa',
    text: 'La antena escucha satélites para ubicarte.',
    action: 'Abrir mapa',
    route: '/map',
    left: true,
    y: 34,
  ),
  PhonePart.motion: (
    name: 'Movimiento',
    text: 'El giroscopio nota hasta el pulso de tu mano.',
    action: 'Ver en vivo',
    route: '/motion',
    left: true,
    y: 186,
  ),
  PhonePart.compass: (
    name: 'Brújula',
    text: 'El magnetómetro siente el norte de la Tierra.',
    action: 'Abrir brújula',
    route: '/compass',
    left: false,
    y: 87,
  ),
  PhonePart.background: (
    name: 'Segundo plano',
    text: 'Sigue descargando aunque cierres la app.',
    action: 'Ver colección',
    route: '/collection',
    left: false,
    y: 189,
  ),
  PhonePart.fingerprint: (
    name: 'Huella',
    text: 'Tu huella nunca sale del teléfono.',
    action: 'Probar lector',
    route: '/biometrics',
    left: true,
    y: 388,
  ),
};

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      backgroundColor: colors.sky,
      body: SafeArea(
        bottom: false,
        child: FillOrScroll(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text('Native Hub', style: serif(34)),
                    Text(
                      'Toca una pieza',
                      style: TextStyle(height: 1.8, color: colors.muted),
                    ),
                  ],
                ),
              ),
              const UpdateBanner(),
              const Expanded(
                child: ShrinkableArt(
                  minHeight: 300,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: FittedBox(child: _OpenPhone()),
                  ),
                ),
              ),
              const _ReadingPanel(),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpenPhone extends ConsumerWidget {
  const _OpenPhone();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final selected = ref.watch(selectedPartProvider);
    final select = ref.read(selectedPartProvider.notifier).select;
    final highlight = Theme.of(context).brightness == Brightness.dark
        ? AppColors.coral
        : AppColors.red;

    return SizedBox.fromSize(
      size: PhonePainter.size,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: PhonePainter(
                showLines: true,
                colorOf: (part) => part == selected ? highlight : colors.part,
              ),
            ),
          ),
          for (final MapEntry(key: part, value: area)
              in PhonePainter.areas.entries)
            Positioned.fromRect(
              rect: area,
              // La etiqueta ya ofrece la misma acción a los lectores de pantalla.
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: () => select(part),
              ),
            ),
          for (final MapEntry(key: part, value: info) in _parts.entries)
            Positioned(
              left: info.left ? 0 : null,
              right: info.left ? null : 0,
              top: info.y - 24,
              width: 84,
              height: 48,
              child: Semantics(
                button: true,
                selected: part == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => select(part),
                  child: Align(
                    alignment: info.left
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Text(
                      info.name,
                      textAlign: info.left ? TextAlign.right : TextAlign.left,
                      // El dibujo ya se ajusta entero al espacio disponible.
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: part == selected ? colors.accent : colors.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReadingPanel extends ConsumerWidget {
  const _ReadingPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final part = ref.watch(selectedPartProvider);
    final info = _parts[part]!;
    final button = FilledButton(
      onPressed: () => context.push(info.route),
      child: Text(info.action, textAlign: TextAlign.center),
    );
    // Con letra grande el botón pasa a su propia línea.
    final isStacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return BottomPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            info.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 60,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      ref.watch(partReadingProvider(part)),
                      style: serif(54),
                    ),
                  ),
                ),
              ),
              if (!isStacked) ...[const SizedBox(width: 12), button],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            info.text,
            style: TextStyle(fontSize: 16, color: context.colors.muted),
          ),
          if (isStacked) ...[const SizedBox(height: 12), button],
        ],
      ),
    );
  }
}
