# Native Hub

App Android hecha con Flutter donde tocas cada pieza del teléfono y la ves
trabajar: la brújula, el movimiento, el mapa, la huella y las tareas en segundo
plano. También guarda notas y muestra cómo funciona Riverpod.

| Sección | Qué hay | Carpeta |
|---|---|---|
| Explorar | El teléfono abierto, con el dato en vivo de cada pieza | `lib/features/explore` y `lib/features/native` |
| Notas | Notas locales con Drift, buscador y deshacer | `lib/features/notes` |
| Laboratorio | Cuatro tipos de provider funcionando a la vez | `lib/features/riverpod_lab` |
| Permisos | Para qué sirve cada permiso | `lib/features/native/permissions` |

Los colores y tipografías están en `lib/core/theme/app_theme.dart`. Las fuentes
Inter e Instrument Serif van incluidas en `assets/fonts`, con su licencia OFL.

Creada con Flutter 3.50.4 y Dart 3.14.4.

## Uso

```
flutter pub get
dart run build_runner build   # tras cambiar tablas de Drift o providers con @riverpod
flutter test
flutter run
```

Para generar el APK hace falta Java 21 o superior: con Java 17 falla la revisión
de `google_maps_flutter_android`.

```
flutter build apk --release --split-per-abi
```

## Aviso de versión nueva

Al abrirse, la app compara su versión con la del APK enlazado en
<https://edqs.online/projects/native-hub>. El archivo debe llamarse
`native-hub-<versión>-<número>.apk`, igual que `version` en `pubspec.yaml` pero
con guion en lugar de `+`.

## Google Maps

Los mapas necesitan una clave propia. Ninguno de estos archivos va a git.

- **Android**: en `android/local.properties`, agrega `MAPS_API_KEY=tu_clave`
- **iOS**: crea `ios/Flutter/Secrets.xcconfig` con `MAPS_API_KEY=tu_clave`

## Anuncios

Usa los ID de prueba de Google. Para publicar, cámbialos en
`lib/features/native/ads/ads_service.dart`, `AndroidManifest.xml` e `Info.plist`.

## Deep links

La app abre `https://edqs.online/pokemons/<id>/`. Para que Android verifique el
dominio, copia `website/.well-known/assetlinks.json` a la carpeta
`public/.well-known/` del sitio y publícalo. Debe responder en
`https://edqs.online/.well-known/assetlinks.json`.

El archivo incluye la huella SHA-256 de la firma definitiva.

## Firma de Android

La clave no está en el repositorio. Para firmar, crea `android/key.properties`
con `storeFile`, `storePassword`, `keyAlias` y `keyPassword`. Sin ese archivo, el
APK se firma con la clave de desarrollo y no puede actualizar la app publicada.

En iOS falta agregar la capacidad *Associated Domains* desde Xcode y publicar un
`apple-app-site-association` con tu Team ID.
