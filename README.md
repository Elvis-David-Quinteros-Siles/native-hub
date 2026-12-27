# Native Hub

Una sola app que reúne tres proyectos:

| Módulo | Origen | Carpeta |
|---|---|---|
| Recursos nativos | `flutter-permissions-app` | `lib/features/native` |
| Notas | `flutter-drift-app` | `lib/features/notes` |
| Laboratorio Riverpod | `flutter-reforzamiento` | `lib/features/riverpod_lab` |

Creada con Flutter 3.50.4 y Dart 3.14.4.

## Uso

```
flutter pub get
dart run build_runner build   # tras cambiar tablas de Drift o providers con @riverpod
flutter test
flutter run
```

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

El archivo incluye la huella SHA-256 de la firma de desarrollo de este equipo. Al
publicar la app, agrega también la huella de la firma de producción.

En iOS falta agregar la capacidad *Associated Domains* desde Xcode y publicar un
`apple-app-site-association` con tu Team ID.
