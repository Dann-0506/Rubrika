```text
 ███████████            █████                ███ █████               
░░███░░░░░███          ░░███                ░░░ ░░███                
░███    ░███ █████ ████░███████  ████████  ████ ░███ █████  ██████  
░██████████ ░░███ ░███ ░███░░███░░███░░███░░███ ░███░░███  ░░░░░███ 
░███░░░░░███ ░███ ░███ ░███ ░███ ░███ ░░░  ░███ ░██████░    ███████ 
░███    ░███ ░███ ░███ ░███ ░███ ░███      ░███ ░███░░███  ███░░███ 
█████   █████░░████████████████  █████     █████████ █████░░████████
░░░░░   ░░░░░  ░░░░░░░░░░░░░░░░  ░░░░░     ░░░░░░░░░ ░░░░░  ░░░░░░░░ 
```

**Rubrika** es una aplicación de línea de comandos (CLI) escrita en Ruby para gestionar, catalogar y hacer seguimiento de tu biblioteca personal.
**Versión actual:** `v0.2.0 - Ebla`

---

## Características

- **Gestión de libros:** Registro y eliminación de títulos con autor, editorial y seguimiento de estado de lectura (`:sin_leer`, `:leyendo`, `:abandonado`, `:terminado`).
- **Búsqueda y consulta:** Listado general y filtrado por título o autor.
- **Persistencia local:** Guardado y carga por medio de SQLite.
- **Arquitectura modular:** Dominio y persistencia desacoplados de la interfaz de consola.
---

## Requisitos

- **Ruby** (gestionado mediante [mise](https://mise.jdx.dev/) según el archivo `mise.toml`).
- **Git** para clonar el repositorio.

---

## Instalación y uso

1. **Clona el repositorio e ingresa al directorio:**
   ```bash
   git clone <url-de-tu-repositorio>
   cd Rubrika
   ```

2. **Activa el entorno de Ruby con `mise`:**
   ```bash
   mise install
   ```

3. **Otorga permisos de ejecución y corre la aplicación:**
   ```bash
   chmod +x bin/rubrika
   ./bin/rubrika
   ```

---

## Estructura del proyecto

```text
Rubrika/
├── bin/
│   └── rubrika
├── src/
│   ├── rubrika/
│   │   ├── cli/
│   │   │   ├── app.rb                 # Controlador principal de la CLI
│   │   │   └── banner.rb              # Presentación visual y anner ASCII
│   │   ├── storage/
│   │   │   └── sqlite_storage.rb      # ODBC para SQLite
│   │   ├── controlador.rb             # Conector entre el modelo Libro, el Repositorio, y SQLite
│   │   ├── libro.rb                   # Clase modelo de Libro
│   │   ├── normalizador.rb            # Modulo auxiliar para la normalización de información
│   │   ├── repositorio.rb             # Colección de consultas a la base de datos
│   │   └── version.rb                 # Control de versión de la aplicación
│   └── rubrika.rb                     # Orquestador de carga y espacio de nombres
├── test/                              # Directorio con las pruebas unitarias
│   ├── cli_app_test.rb
│   ├── controlador_test.rb
│   ├── libro_test.rb
│   ├── repositorio_test.rb
│   └── sqlite_storage_test.rb
├── CHANGELOG.md                       # Historial de cambios por versión
├── Gemfile                            # Dependencias del proyecto
├── Gemfile.lock
├── LICENSE.md
├── mise.toml                          # Versión de Ruby fijada para el entorno
├── README.md                          # Este archivo
└── ROADMAP.md                         # Plan de evolución
```

---

## Pruebas

Para ejecutar toda la suite de pruebas unitarias y de integración con Minitest:

```bash
ruby -Isrc -e 'Dir.glob("test/**/*_test.rb").each { |f| require_relative f }'
```

*(O para correr un archivo de prueba específico):*

```bash
ruby -Isrc test/libro_test.rb
```

---

## Roadmap

El desarrollo está organizado en hitos nombrados en honor a bibliotecas históricas (ver detalles completos en [ROADMAP.md](ROADMAP.md)):

- **v0.1 - Ebla:** CRUD básico en CLI, búsqueda, cambio de estado y persistencia en JSON *(completado)*.
- **v0.2 - Asurbanipal:** Edición de libros y migración de almacenamiento a SQLite *(completado)*.
- **v0.3 - Alejandría:** Interfaz de usuario en terminal (TUI).
- **v1.0 - Congreso:** Interfaz web y base de datos PostgreSQL.
- **v1.2 - Dublín:** Validación y autocompletado mediante API externa.

---

## Autor

**Daniel Landero**