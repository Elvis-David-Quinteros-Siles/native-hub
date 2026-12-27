import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_body.dart';
import '../permissions/permissions_provider.dart';
import 'sensors_providers.dart';

class CompassScreen extends ConsumerWidget {
  const CompassScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionsProvider);

    if (!permissions.isGranted(AppPermission.location)) {
      return Scaffold(
        appBar: AppBar(title: const Text('Brújula')),
        body: Center(
          child: FilledButton(
            onPressed: () => ref
                .read(permissionsProvider.notifier)
                .request(AppPermission.location),
            child: const Text('Permitir ubicación'),
          ),
        ),
      );
    }

    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: const Text('Brújula'),
          backgroundColor: Colors.black,
        ),
        body: AsyncBody(
          value: ref.watch(compassProvider),
          builder: (heading) => heading == null
              ? const Center(child: Text('Este dispositivo no tiene brújula'))
              : Center(child: Compass(heading: heading)),
        ),
      ),
    );
  }
}

/// Vueltas acumuladas para ir de [previous] a [heading] (en grados) por el
/// camino más corto, sin dar la vuelta completa al cruzar el norte.
double nextCompassTurns(double turns, double previous, double heading) {
  final diff = (heading - previous + 540) % 360 - 180;
  return turns + diff / 360;
}

class Compass extends StatefulWidget {
  const Compass({super.key, required this.heading});

  final double heading;

  @override
  State<Compass> createState() => _CompassState();
}

class _CompassState extends State<Compass> {
  late double _turns = widget.heading / 360;

  @override
  void didUpdateWidget(Compass oldWidget) {
    super.didUpdateWidget(oldWidget);
    _turns = nextCompassTurns(_turns, oldWidget.heading, widget.heading);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedRotation(
          curve: Curves.easeOut,
          turns: -_turns,
          duration: const Duration(seconds: 1),
          child: Image.asset('assets/images/compass/quadrant-1.png'),
        ),
        Image.asset('assets/images/compass/needle-1.png'),
      ],
    );
  }
}
