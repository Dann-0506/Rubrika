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

---

## Características

- **Gestión de libros:** Registro de títulos con autor, editorial y seguimiento de estado de lectura (`:sin_leer`, `:leyendo`, `:abandonado`, `:terminado`).
- **Búsqueda y consulta:** Listado general y filtrado por título o autor.
- **Persistencia local:** Guardado y carga automática en formato JSON sin necesidad de configurar bases de datos externas.
- **Arquitectura modular:** Dominio desacoplado de la interfaz de consola, preparado para migrar a SQLite, TUI y Web en futuras versiones.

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

3. **Otorga permisos de ejecución (si aún no los tiene) y corre la aplicación:**
   ```bash
   chmod +x bin/rubrika
   ./bin/rubrika
   ```

---

## Estructura del proyecto

```text
Rubrika/
├── bin/
│   └── rubrika               # Punto de entrada ejecutable
├── src/
│   ├── rubrika/               
│   │   ├── cli/
│   │   │   ├── app.rb        # Controlador principal de la CLI
│   │   │   └── banner.rb     # Presentacion visual y banner ASCII
│   │   ├── libro.rb          # Clase modelo de Libro
│   │   └── version.rb        # Control de version de la aplicacion
│   └── rubrika.rb            # Orquestador de carga y espacio de nombres
├── test/
│   └── libro_test.rb         # Pruebas unitaria para la clase Libro
├── Gemfile                   # Dependencias del proyecto
├── Gemfile.lock
├── mise.toml                 # Version de Ruby fijada para el entorno
├── README.md                 # Este archivo
└── ROADMAP.md                # Plan de evolucion
```

---

## Pruebas

Para ejecutar la suite de pruebas unitarias con Minitest:

```bash
ruby -Isrc:test test/libro_test.rb
```

*(O para correr todos los archivos de prueba en `test/`):*

```bash
ruby -Isrc:test -e 'Dir.glob("test/**/*_test.rb").each { |f| require_relative f }'
```

---

## Roadmap

El desarrollo está organizado en hitos nombrados en honor a bibliotecas históricas (ver detalles completos en [ROADMAP.md](ROADMAP.md)):

- **v0.1 - Ebla:** CRUD básico en CLI, búsqueda, cambio de estado y persistencia en JSON *(en desarrollo)*.
- **v0.2 - Asurbanipal:** Edición, eliminación y migración de almacenamiento a SQLite.
- **v0.3 - Alejandría:** Interfaz de usuario en terminal (TUI).
- **v1.0 - Congreso:** Interfaz web y base de datos PostgreSQL.
- **v1.2 - Dublín:** Validación y autocompletado mediante API externa.

---

## Autor

**Daniel Landero**