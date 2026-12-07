# frozen_string_literal: true

require_relative "libro"

module Rubrika
  class Repositorio
    def initialize(storage)
      @storage = storage
    end

    def consultar
      filas = @storage.ejecutar(
        <<~SQL
          SELECT
            libros.id,
            libros.titulo,
            libros.edicion,
            editoriales.nombre AS editorial,
            libros.estado
          FROM libros
          INNER JOIN editoriales ON editoriales.id = libros.editorial_id
          ORDER BY libros.id ASC
        SQL
      )

      filas.map { |fila| hidratar_libro(fila) }
    end

    def guardar(libro)
      nuevo_id = nil

      @storage.transaccion do
        editorial_id = obtener_o_crear_editorial_id(libro.editorial)

        @storage.ejecutar(
          <<~SQL,
            INSERT INTO libros (titulo, edicion, editorial_id, estado)
            VALUES (?, ?, ?, ?)
          SQL
          [libro.titulo, libro.edicion, editorial_id, libro.estado_codigo]
        )

        nuevo_id = @storage.primer_valor("SELECT last_insert_rowid()")
        asociar_autores(nuevo_id, libro.autores)
      end

      buscar_por_id(nuevo_id)
    end

    def buscar_por_id(id)
      fila = @storage.primera_fila(
        <<~SQL,
          SELECT
            libros.id,
            libros.titulo,
            libros.edicion,
            editoriales.nombre AS editorial,
            libros.estado
          FROM libros
          INNER JOIN editoriales ON editoriales.id = libros.editorial_id
          WHERE libros.id = ?
        SQL
        [id]
      )
      return nil unless fila

      hidratar_libro(fila)
    end

    def buscar_por_titulo(titulo)
      filas = @storage.ejecutar(
        <<~SQL,
          SELECT
            libros.id,
            libros.titulo,
            libros.edicion,
            editoriales.nombre AS editorial,
            libros.estado
          FROM libros
          INNER JOIN editoriales ON editoriales.id = libros.editorial_id
          WHERE libros.titulo LIKE ?
          ORDER BY libros.id ASC
        SQL
        ["%#{titulo}%"]
      )

      filas.map { |fila| hidratar_libro(fila) }
    end

    def buscar_por_autor(autor)
      filas = @storage.ejecutar(
        <<~SQL,
          SELECT DISTINCT
            libros.id,
            libros.titulo,
            libros.edicion,
            editoriales.nombre AS editorial,
            libros.estado
          FROM libros
          INNER JOIN editoriales ON editoriales.id = libros.editorial_id
          INNER JOIN autor_libros ON autor_libros.libro_id = libros.id
          INNER JOIN autores ON autores.id = autor_libros.autor_id
          WHERE autores.nombre LIKE ?
          ORDER BY libros.id ASC
        SQL
        ["%#{autor}%"]
      )

      filas.map { |fila| hidratar_libro(fila) }
    end

    def actualizar(libro)
      raise ArgumentError, "No se puede actualizar un libro sin ID" if libro.id.nil?

      @storage.transaccion do
        editorial_id = obtener_o_crear_editorial_id(libro.editorial)

        @storage.ejecutar(
          <<~SQL,
            UPDATE libros
            SET titulo = ?,
                edicion = ?,
                editorial_id = ?,
                estado = ?
            WHERE id = ?
          SQL
          [libro.titulo, libro.edicion, editorial_id, libro.estado_codigo, libro.id]
        )

        @storage.ejecutar("DELETE FROM autor_libros WHERE libro_id = ?", [libro.id])
        asociar_autores(libro.id, libro.autores)
      end

      buscar_por_id(libro.id)
    end

    def eliminar(libro)
      raise ArgumentError, "No se puede eliminar un libro sin ID" if libro.id.nil?

      @storage.ejecutar("DELETE FROM libros WHERE id = ?", [libro.id])
    end

    private

    def obtener_o_crear_editorial_id(nombre)
      fila = @storage.primera_fila("SELECT id FROM editoriales WHERE nombre = ?", [nombre])
      return fila["id"] if fila

      @storage.ejecutar("INSERT INTO editoriales (nombre) VALUES (?)", [nombre])
      @storage.primer_valor("SELECT last_insert_rowid()")
    end

    def obtener_o_crear_autor_id(nombre)
      fila = @storage.primera_fila("SELECT id FROM autores WHERE nombre = ?", [nombre])
      return fila["id"] if fila

      @storage.ejecutar("INSERT INTO autores (nombre) VALUES (?)", [nombre])
      @storage.primer_valor("SELECT last_insert_rowid()")
    end

    def asociar_autores(libro_id, autores)
      autores.each do |autor|
        autor_id = obtener_o_crear_autor_id(autor[:nombre])

        @storage.ejecutar(
          <<~SQL,
            INSERT INTO autor_libros (libro_id, autor_id, rol, detalle_rol)
            VALUES (?, ?, ?, ?)
          SQL
          [libro_id, autor_id, autor[:rol], autor[:detalle_rol]]
        )
      end
    end

    def consultar_autores_de_libro(libro_id)
      filas = @storage.ejecutar(
        <<~SQL,
          SELECT
            autores.nombre,
            autor_libros.rol,
            autor_libros.detalle_rol
          FROM autor_libros
          INNER JOIN autores ON autores.id = autor_libros.autor_id
          WHERE autor_libros.libro_id = ?
          ORDER BY autor_libros.rowid ASC
        SQL
        [libro_id]
      )

      filas.map do |fila|
        autor = {
          nombre: fila["nombre"],
          rol: fila["rol"]
        }
        autor[:detalle_rol] = fila["detalle_rol"] unless fila["detalle_rol"].nil?
        autor
      end
    end

    def hidratar_libro(fila)
      Libro.new(
        id: fila["id"],
        titulo: fila["titulo"],
        edicion: fila["edicion"],
        editorial: fila["editorial"],
        autores: consultar_autores_de_libro(fila["id"]),
        estado: fila["estado"]
      )
    end
  end
end