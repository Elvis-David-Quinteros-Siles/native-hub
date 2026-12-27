import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:native_hub/features/native/menu/native_menu_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('el inicio lleva a los tres módulos', (tester) async {
    final database = await pumpApp(tester, '/');

    for (final (tile, content) in [
      ('Recursos nativos', 'Giroscopio'),
      ('Notas', 'No hay notas. ¡Crea la primera!'),
      ('Laboratorio Riverpod', 'Stream Provider'),
    ]) {
      await tester.tap(find.text(tile));
      await settle(tester);
      expect(find.text(content), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
    }

    await closeApp(tester, database);
  });

  testWidgets('crea, valida y edita una nota', (tester) async {
    final database = await pumpApp(tester, '/notes');

    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.tap(find.text('Crear nota'));
    await settle(tester);
    expect(find.text('Este campo es obligatorio'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).first, 'Compras');
    await tester.enterText(find.byType(TextFormField).last, 'Pan y café');
    await tester.tap(find.text('Crear nota'));
    await settle(tester);
    expect(find.text('Compras'), findsOneWidget);

    await tester.tap(find.text('Compras'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Mercado');
    await tester.tap(find.text('Guardar cambios'));
    await settle(tester);
    expect(find.text('Mercado'), findsOneWidget);
    expect(find.text('Compras'), findsNothing);

    await closeApp(tester, database);
  });

  testWidgets('un deep link abre el pokémon y permite volver', (tester) async {
    final database = await pumpApp(tester, '/pokemons/4/');

    expect(find.text('pokemon-4'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Pokémons'), findsOneWidget);

    await closeApp(tester, database);
  });

  // Sin plugins nativos, cada pantalla debe mostrar un estado válido
  // (carga o error) en lugar de fallar.
  for (final route in [
    for (final item in nativeMenuItems) item.route,
    '/permissions',
    '/lab/provider',
    '/lab/future',
    '/lab/stream',
    '/lab/notifier',
  ]) {
    testWidgets('$route se abre sin errores', (tester) async {
      final database = await pumpApp(tester, route);

      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsWidgets);

      await closeApp(tester, database);
    });
  }
}
