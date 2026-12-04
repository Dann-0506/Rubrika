# frozen_string_literal: true

module Rubrika
  class Biblioteca
    attr_reader :libros

    def initialize(libros = [])
      @libros = libros
    end

    def agregar_libro(libro)
      @libros << libro
    end

    def eliminar_libro(libro)
      @libros.delete(libro)
    end

    def buscar_libros_por_titulo(titulo)
      @libros.select { |libro| libro.titulo.downcase.include?(titulo.downcase) }
    end

    def buscar_libros_por_autor(autor)
      @libros.select { |libro| libro.autor.downcase.include?(autor.downcase) }
    end

    def to_a
      @libros.map(&:to_h)
    end

    def self.from_a(registros)
      raise ArgumentError, 'Se esperaba un Array' unless registros.is_a?(Array)

      libros = registros.map { |item| Libro.from_h(item) }
      new(libros)
    end
  end
end