import 'package:material_ui/material_ui.dart';

import '../../core/widgets/menu_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Native Hub')),
      body: ListView(
        children: const [
          MenuTile(
            title: 'Recursos nativos',
            subtitle: 'Sensores, ubicación, biometría, anuncios y más',
            location: '/native',
            icon: Icons.phone_android,
          ),
          MenuTile(
            title: 'Notas',
            subtitle: 'Base de datos local con Drift',
            location: '/notes',
            icon: Icons.sticky_note_2_outlined,
          ),
          MenuTile(
            title: 'Laboratorio Riverpod',
            subtitle: 'Ejemplos de providers',
            location: '/lab',
            icon: Icons.science_outlined,
          ),
        ],
      ),
    );
  }
}
