# Changelog

Todos los cambios relevantes de **Rubrika** se documentan en este archivo.

El formato está basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y este proyecto sigue [Semantic Versioning](https://semver.org/lang/es/).

## [0.1.0] - Ebla - 2026-12-04

### Added

- Modelo `Rubrika::Libro` con validación y normalización de campos (`titulo`, `autor`, `editorial`), transiciones de estado (`:sin_leer`, `:leyendo`, `:abandonado`, `:terminado`) y reconstrucción con `Libro.from_h`.
- Modelo `Rubrika::Biblioteca` con gestión de colección (`agregar_libro`, `eliminar_libro`), búsqueda por título o autor y reconstrucción con `Biblioteca.from_a`.
- Persistencia local en JSON mediante `Rubrika::Storage::JsonStore` con creación automática de directorios y manejo seguro de archivos inexistentes o vacíos.
- Interfaz interactiva de consola (`Rubrika::CLI::App` y `Rubrika::CLI::Banner`) con ejecutable `bin/rubrika`.
- Suite de pruebas en Minitest (`test/libro_test.rb`, `test/biblioteca_test.rb`, `test/json_store_test.rb`, `test/cli_app_test.rb`).