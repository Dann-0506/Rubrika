# frozen_string_literal: true

module Rubrika
  class Libro
    attr_reader :titulo, :autor, :editorial, :estado

    def initialize(titulo:, autor:, editorial:)
      @titulo = normalizar_texto(titulo, campo: 'Título')
      @autor = normalizar_texto(autor, campo: 'Autor')
      @editorial = normalizar_texto(editorial, campo: 'Editorial')
      @estado = :sin_leer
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

    def self.from_h(hash)
      raise ArgumentError, 'Se esperaba un Hash' unless hash.is_a?(Hash)

      datos = hash.transform_keys(&:to_sym)
      libro = new(
        titulo: datos[:titulo],
        autor: datos[:autor],
        editorial: datos[:editorial]
      )

      restaurar_estado(libro, datos[:estado])
      libro
    end

    def self.restaurar_estado(libro, estado)
      estado_normalizado = (estado || :sin_leer).to_sym

      case estado_normalizado
      when :sin_leer
        libro.instance_variable_set(:@estado, :sin_leer)
      when :leyendo
        libro.instance_variable_set(:@estado, :leyendo)
      when :abandonado
        libro.instance_variable_set(:@estado, :abandonado)
      when :terminado
        libro.instance_variable_set(:@estado, :terminado)
      else
        raise ArgumentError, "Estado desconocido: #{estado}"
      end
    end

    private

    def normalizar_texto(param, campo:)
      limpio = param.strip
      raise ArgumentError, "#{campo} no puede estar vacío" if limpio.empty?

      limpio
    end
  end
end