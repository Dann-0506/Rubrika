# Rubrika Roadmap

Este documento describe la evolucion planificada de **Rubrika**, desde una aplicacion CLI en Ruby con almacenamiento en JSON, pasando por el almacenamiento en SQLite, hasta una aplicacion web con Rails.

---

## v0.1.0 - Ebla (Completado)

**Objetivo para el proyecto:** Establecer una base en Ruby para las expansiones de la aplicion.

**Objetivo personal:** Introducirme a los conceptos fundamentales de la programacion en Ruby.

- Modelo incial de dominio (`Libro`y coleccion: `Biblioteca`) en Ruby.
- Interfaz basica en linea de comandos (`CLI::App`).
- Persistencia local en formato JSON.
- Pruebas unitarias con Minitest.

---

## v0.2.0 - Asurbanipal (En proceso)

**Objetivo para el proyecto:** Consolidar un modelo por capas, siguiendo el patron MVC, migrando el almacenamiento a una base de datos relacional ligera.

**Objetivo personal:** Explorar distintas formas de almacenamiento, empezando con la base de datos por defecto de Rails, SQLite.

- **Esquema Relacional**
    - Tablas normalizadas: `autores`, `libros`, `editoriales`, con una tabla puente `autor_libros` con roles por libro (`autor`, `coautor`, `traductor`, `ilustrador`).
    - Integridad referencial y transacciones atomicas.
- **Arquitectura por Capas**
    - `Rubrika::Libro::Modelo`: Modelo individual con validaciones de dominio y estado de lectura.
    - `Rubrika::Libro::Controlador`: Orquestador de casos de uso entre la interfaz y el motor SQL.
    - `Rubrika::Libro::Repositorio`: Capa de persistencia con las consultas, normalizacion de datos y manejo de conexiones.
- **Operaciones Principales**
    - Registro, listado, actualizacion de estado y eliminacion de libros.
    - Consulta de libros filtrados por autor.

---

## v0.3.0 - Alejandría

**Objetivo para el proyecto:** Enriquecer la experiencia en terminal y ampliar el dominio con notas de lectura.

**Objetivo personal:** Conocer diferentes formas de diseño de interfaces explorando la creacion de TUI.

- **Interfaz TUI**
    - Navegacion interactiva por teclado
    - Filtrado rapido por estado de lectura, autor y editorial.
- **Nuevas funcionalidades**
    - Registro de fragmentos destacados por numero de pagina vinculado al libro.
    - Notas personales, valoracion y fecha de finalizacion de lectura.
- **Buqueda ampliada**
    - Busqueda por texto en titulos, autores y citas guardadas.

---

## v1.0.0 - Congreso

**Objetivo para el proyecto:** Llevar Rubrika a la web manteniendo la identidad y reglas de dominio.

**Objetivo personal:** Explorar el funcionamiento de Rails y el manejo de Active Record para el manejo de la persistencia.

- **Migracion a Ruby on Rails**
    - Mapeo del esquema relacional a modelos **Active Record**.
    - Migraciones formales y preservacion de datos existentes en SQLite3.
- **Interfaz Web y API**
    - Gestion completa del catalogo, historial de lectura, citas y reseñas desde el navegador.

---

## v1.1.0 - Dublin

**Objetivo para el proyecto:** Extraer conocimiento del historial de lectura acumulada.

**Objetivo personal:** Indagar en las formas en que Ruby maneja el analisis de datos y la integracion con servicios externos.

- **Estadisticas de lectura**
    -Libros terminados por año, autores mas leidos, tasa de abandono y distribucion por editorial.
- **Motor de recomendacion**
    - Sugerencias de proximas lecturas basada en autores recurrentes, libros pendientes y afinidad tematica.
    - Sugerencias de compras basada en autores recurrentes y reseñas.