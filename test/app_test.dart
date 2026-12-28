import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:native_hub/core/database/database.dart';
import 'package:native_hub/features/app_update/app_update.dart';
import 'package:native_hub/features/native/permissions/permissions_provider.dart';
import 'package:native_hub/features/native/pokemons/domain/pokemon.dart';
import 'package:native_hub/features/native/sensors/sensors_providers.dart';

import 'helpers.dart';

void main() {
  testWidgets('la barra inferior lleva a las cuatro secciones', (tester) async {
    final database = await pumpApp(tester, '/');
    expect(find.text('Native Hub'), findsOneWidget);

    for (final (tab, content) in [
      ('Notas', 'Todavía no tienes notas.\nEscribe la primera.'),
      ('Laboratorio', '4 invitados'),
      ('Permisos', 'Solo para probar'),
      ('Explorar', 'Toca una pieza'),
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await settle(tester);
      expect(find.text(content), findsOneWidget);
    }

    await closeApp(tester, database);
  });

  testWidgets('tocar una pieza muestra su dato y abre su pantalla', (
    tester,
  ) async {
    final database = await pumpApp(
      tester,
      '/',
      overrides: [
        permissionsProvider.overrideWith(() => FakePermissions({})),
        compassProvider.overrideWith((ref) => Stream.value(47.2)),
      ],
    );
    expect(find.text('47°'), findsOneWidget);

    // Sin permiso se avisa, pero no se pide desde Explorar.
    await tester.tap(find.text('Mapa'));
    await settle(tester);
    expect(find.text('Sin permiso'), findsOneWidget);
    await tester.tap(find.text('Abrir mapa'));
    await settle(tester);
    expect(find.text('El mapa necesita saber dónde estás'), findsOneWidget);
    await tester.tap(find.text('Ahora no'));
    await settle(tester);

    await tester.tap(find.text('Segundo plano'));
    await settle(tester);
    expect(find.text('0 guardados'), findsOneWidget);

    await closeApp(tester, database);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('avisa de una versión nueva y se puede cerrar (letra x$scale)', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(320, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final launched = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          if (call.method == 'launch') {
            launched.add((call.arguments as Map)['url'] as String);
          }
          return true;
        },
      );

      const url =
          'https://storage.edqs.online/portfolio-media/apps/native-hub-0.2.0-9.apk';
      final database = await pumpApp(
        tester,
        '/',
        update: newerVersion(url, 5),
        overrides: [compassProvider.overrideWith((ref) => Stream.value(47.2))],
      );
      expect(find.text('Hay una versión nueva: 0.2.0-9'), findsOneWidget);

      await tester.tap(find.text('Descargar'));
      await settle(tester);
      expect(launched, [url]);

      await tester.tap(find.byTooltip('Cerrar aviso'));
      await settle(tester);
      expect(find.text('Descargar'), findsNothing);

      await closeApp(tester, database);
    });
  }

  testWidgets('el botón Atrás vuelve a Explorar sin salir de la app', (
    tester,
  ) async {
    final database = await pumpApp(
      tester,
      '/',
      overrides: [
        permissionsProvider.overrideWith(() => FakePermissions({})),
        compassProvider.overrideWith((ref) => Stream.value(47.2)),
      ],
    );

    for (final (part, action, content) in [
      ('Brújula', 'Abrir brújula', 'Fijar este rumbo'),
      ('Mapa', 'Abrir mapa', 'Ahora no'),
    ]) {
      await tester.tap(find.text(part).first);
      await settle(tester);
      await tester.tap(find.text(action));
      await settle(tester);
      expect(find.text(content), findsOneWidget);

      // Lo que Android envía al pulsar Atrás; false cerraría la app.
      expect(await tester.binding.handlePopRoute(), isTrue);
      await settle(tester);
      expect(find.text(content), findsNothing);
      expect(find.text('Toca una pieza'), findsOneWidget);
    }

    await closeApp(tester, database);
  });

  testWidgets('la hora y la batería se leen en claro y en oscuro', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    void expectIcons(Brightness icons) =>
        expect(SystemChrome.latestStyle?.statusBarIconBrightness, icons);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    final database = await pumpApp(
      tester,
      '/',
      overrides: [
        permissionsProvider.overrideWith(() => FakePermissions({})),
        compassProvider.overrideWith((ref) => Stream.value(47.2)),
      ],
    );
    expectIcons(Brightness.dark);

    // La brújula siempre es oscura; al volver, Explorar recupera los suyos.
    await tester.tap(find.text('Abrir brújula'));
    await settle(tester);
    expectIcons(Brightness.light);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expectIcons(Brightness.dark);

    // Una pantalla clara con AppBar.
    await tester.tap(find.text('Notas'));
    await settle(tester);
    await tester.tap(find.text('Nueva nota'));
    await settle(tester);
    expectIcons(Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await settle(tester);
    expectIcons(Brightness.light);

    await closeApp(tester, database);
  });

  testWidgets('la brújula fija y suelta un rumbo', (tester) async {
    final database = await pumpApp(
      tester,
      '/compass',
      overrides: [compassProvider.overrideWith((ref) => Stream.value(47.2))],
    );

    expect(find.text('Noreste'), findsOneWidget);
    await tester.tap(find.text('Fijar este rumbo'));
    await settle(tester);
    expect(find.text('Vas en el rumbo fijado'), findsOneWidget);
    await tester.tap(find.text('Soltar rumbo'));
    await settle(tester);
    expect(find.text('Fijar este rumbo'), findsOneWidget);

    await closeApp(tester, database);
  });

  testWidgets('Movimiento cambia de sensor', (tester) async {
    final database = await pumpApp(
      tester,
      '/motion',
      overrides: [
        gyroscopeProvider.overrideWith(
          (ref) => Stream.value((x: 3.0, y: 4.0, z: 0.0)),
        ),
        magnetometerProvider.overrideWith(
          (ref) => Stream.value((x: 0.0, y: 0.0, z: -48.0)),
        ),
      ],
    );

    expect(find.textContaining('5,00 rad/s'), findsOneWidget);
    await tester.tap(find.text('Imán'));
    await settle(tester);
    expect(find.textContaining('48 µT'), findsOneWidget);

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

  testWidgets('busca, elimina y recupera una nota', (tester) async {
    final database = await pumpApp(tester, '/notes');
    for (final (title, important) in [('Ideas', false), ('Compras', true)]) {
      await database.notesDao.insertNote(
        NotesCompanion.insert(
          title: title,
          body: 'Texto',
          isImportant: Value(important),
        ),
      );
    }
    await settle(tester);

    await tester.enterText(find.byType(TextField), 'idéas');
    await settle(tester);
    expect(find.text('Ideas'), findsOneWidget);
    expect(find.text('Compras'), findsNothing);
    await tester.enterText(find.byType(TextField), '');
    await settle(tester);

    await tester.drag(find.text('Compras'), const Offset(-500, 0));
    await settle(tester);
    expect(find.text('Compras'), findsNothing);
    await tester.tap(find.text('Deshacer'));
    await settle(tester);
    expect(find.text('Compras'), findsOneWidget);

    await closeApp(tester, database);
  });

  testWidgets('la colección destaca el último pokémon', (tester) async {
    final database = await pumpApp(tester, '/collection');
    expect(find.text('Aún vacía'), findsOneWidget);

    await database.pokemonsDao.insertPokemon(
      const Pokemon(id: 1, name: 'bulbasaur', spriteFront: ''),
    );
    await settle(tester);
    expect(find.text('El último en llegar'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsNWidgets(2));
    expect(find.text('N.º 2'), findsOneWidget);

    await closeApp(tester, database);
  });

  testWidgets('un deep link abre el pokémon y permite volver', (tester) async {
    final database = await pumpApp(tester, '/pokemons/4/');

    expect(find.text('Pokemon-4'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Pokémons'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.text('Native Hub'), findsOneWidget);

    await closeApp(tester, database);
  });

  // Sin plugins nativos, cada pantalla debe mostrar un estado válido
  // (carga o error) en lugar de fallar. Se prueba también en un teléfono
  // pequeño con la letra al 200 %.
  const routes = [
    '/',
    '/notes',
    '/notes/new',
    '/lab',
    '/lab/guests',
    '/permissions',
    '/compass',
    '/motion',
    '/motion/ball',
    '/map',
    '/biometrics',
    '/collection',
    '/pokemons',
    '/pokemons/1',
    '/badge',
    '/ads',
    '/ads/fullscreen',
    '/ads/rewarded',
  ];
  for (final route in routes) {
    testWidgets('$route se abre sin errores', (tester) async {
      final database = await pumpApp(tester, route);

      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsWidgets);

      await closeApp(tester, database);
    });

    testWidgets('$route cabe en pantalla pequeña con letra grande', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);

      final database = await pumpApp(
        tester,
        route,
        overrides: [
          compassProvider.overrideWith((ref) => Stream.value(47.2)),
          gyroscopeProvider.overrideWith(
            (ref) => Stream.value((x: 0.3, y: 0.2, z: 0.1)),
          ),
        ],
      );

      expect(tester.takeException(), isNull);

      await closeApp(tester, database);
    });
  }
}
