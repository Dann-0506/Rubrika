# frozen_string_literal: false

module Rubrika
  class Libro
    attr_reader :titulo, :autor, :editorial, :estado

    def initialize(titulo:, autor:, editorial:)
      @titulo = normalizar_texto(titulo, campo: 'Título')
      @autor = normalizar_texto(autor, campo: 'Autor')
      @editorial = normalizar_texto(editorial, campo: 'Editorial')
      @estado = :sin_leer
    end

    def normalizar_texto(param, campo:)
      limpio = param.strip
      raise ArgumentError, "#{campo} no puede estar vacío" if limpio.empty?

      limpio
    end

    def to_h
      {
        titulo: @titulo,
        autor: @autor,
        editorial: @editorial,
        estado: @estado
      }
    end

    def empezar_a_leer
      @estado = :leyendo
    end

    def abandonar
      @estado = :abandonado
    end

    def terminar
      @estado = :terminado
    end
  end
end