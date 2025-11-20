**MovieDB App**
Aplicación móvil construida con Flutter que muestra información de películas usando una arquitectura en capas (Clean Architecture) y BLoC para la gestión del estado.

**Resumen**
- **Propósito:** Mostrar películas populares, detalles, gestionar favoritos y ajustes de la app.
- **Stack:** Flutter, Dart, BLoC, repositorio remoto/local, inyección de dependencias.

**Estructura Principal**
- **`lib/core`**: Constantes, rutas, inyección de dependencias, temas y utilidades.
- **`lib/data`**: Fuentes de datos (`datasources`), modelos y la implementación del repositorio.
- **`lib/domain`**: Entidades, repositorios abstractos y casos de uso (usecases).
- **`lib/presentation`**: BLoC, páginas (`pages`) y widgets.

**Características**
- Pantalla principal con lista de películas populares.
- Página de detalle de cada película.
- Gestión de favoritos (local).
- Página de ajustes para preferencias de la aplicación.
- Arquitectura limpia y separación clara entre capas.

**Archivos/claves a revisar**
- `lib/main.dart`: Punto de entrada de la aplicación.
- `lib/core/di/injection_container.dart`: Registro de dependencias.
- `lib/core/constants/api_constants.dart`: Constantes relacionadas con la API.
- `lib/data/datasources/movie_remote_datasource.dart`: Llamadas a la API remota.
- `lib/data/datasources/movie_local_datasource.dart`: Almacenamiento local de favoritos.
- `lib/presentation/bloc`: Implementación de los BLoC (movies, favorites, settings).

**Requisitos previos**
- Tener instalado Flutter (estable): `https://flutter.dev`
- SDK de Dart incluido con Flutter.
- Dispositivo o emulador Android / iOS configurado.

**Instalación & ejecución**
- Clonar el repositorio:

```
git clone https://github.com/Bratt-ec/movie-explorer-db.git
cd movie-explorer-db
```

- Obtener dependencias:

```
flutter pub get
```

- Ejecutar la app en modo desarrollo:

```
flutter run
```

**Variables de entorno / API Key**
- Revisa `lib/core/constants/api_constants.dart`  dónde debe colocarse la API Key de la API de películas.
- Obtener api en https://www.themoviedb.org/subscription

**Comandos útiles**
- Analizar código: `flutter analyze`
- Ejecutar tests unitarios: `flutter test`
- Formatear código: `flutter format .`

**Testing**
- Las pruebas de unidad se encuentran en la carpeta `test/`. Ejecuta `flutter test` para correrlas.
