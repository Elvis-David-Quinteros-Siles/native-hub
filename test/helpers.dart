import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:native_hub/app.dart';
import 'package:native_hub/core/database/database.dart';
import 'package:native_hub/core/providers/database_provider.dart';
import 'package:native_hub/core/router/app_router.dart';
import 'package:native_hub/features/native/permissions/permissions_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:native_hub/features/native/pokemons/data/pokemons_repository.dart';
import 'package:native_hub/features/native/pokemons/domain/pokemon.dart';
import 'package:native_hub/features/native/pokemons/providers/pokemons_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/widgets.dart';

/// Permisos fijos, sin consultar al sistema.
class FakePermissions extends PermissionsNotifier {
  FakePermissions(this.granted);

  final Set<AppPermission> granted;

  @override
  PermissionsState build() => PermissionsState({
    for (final permission in granted) permission: PermissionStatus.granted,
  });

  @override
  Future<void> check() async {}
}

class FakePokemonsRepository extends PokemonsRepository {
  @override
  Future<Pokemon> getPokemon(String id) async =>
      Pokemon(id: int.parse(id), name: 'pokemon-$id', spriteFront: '');
}

/// Abre la app real en [location], con base de datos en memoria y sin red.
///
/// [overrides] reemplaza sensores y permisos, que no existen en las pruebas.
Future<AppDatabase> pumpApp(
  WidgetTester tester,
  String location, {
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({'showAds': false});
  final database = AppDatabase(NativeDatabase.memory());

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        pokemonsRepositoryProvider.overrideWithValue(FakePokemonsRepository()),
        ...overrides,
      ],
      child: NativeHubApp(router: createRouter(initialLocation: location)),
    ),
  );
  await settle(tester);

  return database;
}

/// pumpAndSettle no sirve con indicadores de carga infinitos.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Desmonta la app y cierra la base de datos, sin dejar timers pendientes.
Future<void> closeApp(WidgetTester tester, AppDatabase database) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
  await database.close();
}
