import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Barra inferior con las cuatro secciones principales.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.colors.line)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              label: 'Explorar',
            ),
            NavigationDestination(
              icon: Icon(Icons.sticky_note_2_outlined),
              label: 'Notas',
            ),
            NavigationDestination(
              icon: Icon(Icons.science_outlined),
              label: 'Laboratorio',
            ),
            NavigationDestination(
              icon: Icon(Icons.verified_user_outlined),
              label: 'Permisos',
            ),
          ],
        ),
      ),
    );
  }
}
