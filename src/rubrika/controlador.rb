# frozen_string_literal: true

module Rubrika
  class Controlador
    
    def initialize(ruta_bd: nil, db: nil, repositorio: nil)
      if repositorio
        @repositorio = repositorio
      else
        @db = db || Storage::SqliteStorage.new(ruta_bd)
        @repositorio = Repositorio.new(@db)
      end
    end

    def cerrar_db
      @db&.cerrar
    end

    def listar
      libros = @repositorio.consultar
      { ok: true, data: libros }
    end

    def registrar(titulo:, edicion: nil, editorial:, autores:)
      libro = Libro.new(
        titulo: titulo,
        edicion: edicion,
        editorial: editorial,
        autores: autores
      )
      guardado = @repositorio.guardar(libro)
      { ok: true, data: guardado }
    rescue ArgumentError => e
      { ok: false, message: e.message }
    end

    def actualizar_estado(id:, estado_nuevo:)
      libro = @repositorio.buscar_por_id(id)
      return { ok: false, message: "Libro no encontrado" } unless libro

      libro.cambiar_estado(estado_nuevo)
      actualizado = @repositorio.actualizar(libro)
      { ok: true, data: actualizado }
    rescue ArgumentError => e
      { ok: false, message: e.message }
    end

    def editar(id:, titulo: Rubrika::Libro::SIN_CAMBIO, edicion: Rubrika::Libro::SIN_CAMBIO, editorial: Rubrika::Libro::SIN_CAMBIO, autores: Rubrika::Libro::SIN_CAMBIO)
      libro = @repositorio.buscar_por_id(id)
      return { ok: false, message: "Libro no encontrado" } unless libro

      libro.editar(
        titulo: titulo,
        edicion: edicion,
        editorial: editorial,
        autores: autores
      )
      actualizado = @repositorio.actualizar(libro)
      { ok: true, data: actualizado }
    rescue ArgumentError => e
      { ok: false, message: e.message }
    end

    def eliminar(id:)
      libro = @repositorio.buscar_por_id(id)
      return { ok: false, message: "Libro no encontrado" } unless libro

      @repositorio.eliminar(libro)
      { ok: true, message: "Libro eliminado correctamente"}
    rescue ArgumentError => e
      { ok: false, message: e.message }
    end

    def buscar_por_titulo(titulo:)
      limpio = Normalizador.limpiar_espacios(titulo)
      return { ok: false, message: "Se debe indicar un título para buscar" } if limpio.nil?
      
      libros = @repositorio.buscar_por_titulo(limpio)
      return { ok: false, message: "No se encontraron libros con ese título" } if libros.empty?

      { ok: true, data: libros}
    end

    def buscar_por_autor(autor:)
      limpio = Normalizador.limpiar_espacios(autor)
      return { ok: false, message: "Se debe indicar un autor para buscar" } if limpio.nil?

      libros = @repositorio.buscar_por_autor(limpio)
      return { ok: false, message: "No se encontraron libros para ese autor" } if libros.empty?

      { ok: true, data: libros }
    end
  end
end