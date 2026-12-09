# Changelog

Todos los cambios relevantes de **Rubrika** se documentan en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y este proyecto sigue [Semantic Versioning](https://semver.org/lang/es/).

## [0.2.0] - Asurbanipal - 20206-12-09

### Added

- Almacenamiento relacional con SQLite mediante `Rubrika::Storage::SqliteStorage` (`PRAGMA foreign_keys = ON`, `busy_timeout`, `journal_mode = WAL` y migraciones con `user_version`).
- Capa de persistencia con `Rubrika::Repositorio` para transacciones atómicas, gestión de editoriales y múltiples participantes (`autor_libros` con `nombre`, `rol` y `detalle_rol` opcional) e hidratación de objetos `Libro`.
- Capa de aplicación con `Rubrika::Controlador` devolviendo respuestas estructuradas (`{ ok: true, data: ... }` o `{ ok: false, message: ... }`).
- Módulo `Rubrika::Normalizador` para limpieza de espacios, capitalización de iniciales y normalización de participantes.
- Soporte para edición selectiva de libros (`titulo`, `edicion`, `editorial` y `autores`) mediante `Rubrika::Libro#editar` y flujo interactivo en `Rubrika::CLI::App` sin modificar el estado.
- Pruebas en Minitest para `SqliteStorage`, `Repositorio`, `Controlador`, `Libro` y `CLI::App` con bases en `:memory:`.

### Changed

- Actualizado `Rubrika::Libro` con `edicion` opcional, colección de múltiples participantes (`autores`), estados `:sin_empezar`, `:leyendo`, `:terminado` y `:abandonado`, y bloqueo para volver a `:sin_empezar` una vez iniciado el libro.
- Migrada `Rubrika::CLI::App` para operar exclusivamente a través de `Rubrika::Controlador` y separar la numeración visual en pantalla (`1..N`) del `id` interno de la base de datos.

### Removed

- Eliminada la persistencia en JSON (`JsonStore`) y la clase `Rubrika::Biblioteca` en favor de `SqliteStorage` y `Repositorio`.

## [0.1.0] - Ebla - 2026-12-04

### Added

- Modelo `Rubrika::Libro` con validación y normalización de campos (`titulo`, `autor`, `editorial`), transiciones de estado (`:sin_leer`, `:leyendo`, `:abandonado`, `:terminado`) y reconstrucción con `Libro.from_h`.
- Modelo `Rubrika::Biblioteca` con gestión de colección (`agregar_libro`, `eliminar_libro`), búsqueda por título o autor y reconstrucción con `Biblioteca.from_a`.
- Persistencia local en JSON mediante `Rubrika::Storage::JsonStore` con creación automática de directorios y manejo seguro de archivos inexistentes o vacíos.
- Interfaz interactiva de consola (`Rubrika::CLI::App` y `Rubrika::CLI::Banner`) con ejecutable `bin/rubrika`.
- Suite de pruebas en Minitest (`test/libro_test.rb`, `test/biblioteca_test.rb`, `test/json_store_test.rb`, `test/cli_app_test.rb`).