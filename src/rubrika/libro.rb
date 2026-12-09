# frozen_string_literal: true

module Rubrika
  class Libro
    SIN_CAMBIO = Object.new.freeze

    ESTADOS = {
      0 => :sin_empezar,
      1 => :leyendo,
      2 => :terminado,
      3 => :abandonado
    }.freeze

    ESTADOS_POR_CODIGO = ESTADOS.invert.freeze

    attr_reader :id, :titulo, :edicion, :editorial, :autores, :estado

    def initialize(id: nil, titulo:, edicion: nil, editorial:, autores:, estado: 0)
      @id = id
      @titulo = validar_obligatorio(Normalizador.capitalizar_iniciales(titulo), campo: "título")
      @edicion = Normalizador.capitalizar_iniciales(edicion)
      @editorial = validar_obligatorio(Normalizador.capitalizar_iniciales(editorial), campo: "editorial")
      @autores = validar_autores(Normalizador.normalizar_autores(autores))
      @estado = resolver_estado(estado)
    end

    def cambiar_estado(nuevo_estado)
      destino = resolver_estado(nuevo_estado)

      if @estado != :sin_empezar && destino == :sin_empezar
        raise ArgumentError, "Un libro ya iniciado no puede volver a estado sin empezar"
      end

      @estado = destino
    end

    def estado_codigo
      ESTADOS_POR_CODIGO.fetch(@estado)
    end

    def editar(titulo: SIN_CAMBIO, edicion: SIN_CAMBIO, editorial: SIN_CAMBIO, autores: SIN_CAMBIO)
      nuevo_titulo =
        if titulo.equal?(SIN_CAMBIO)
          @titulo
        else
          validar_obligatorio(Normalizador.capitalizar_iniciales(titulo), campo: "título")
        end
      nueva_edicion =
        edicion.equal?(SIN_CAMBIO) ? @edicion : Normalizador.capitalizar_iniciales(edicion)
      nueva_editorial =
        if editorial.equal?(SIN_CAMBIO)
          @editorial
        else
          validar_obligatorio(Normalizador.capitalizar_iniciales(editorial), campo: "editorial")
        end
      nuevos_autores =
        autores.equal?(SIN_CAMBIO) ? @autores : validar_autores(Normalizador.normalizar_autores(autores))

      @titulo = nuevo_titulo
      @edicion = nueva_edicion
      @editorial = nueva_editorial
      @autores = nuevos_autores
      self
    end

    private

    def resolver_estado(estado)
      return ESTADOS.fetch(estado) if ESTADOS.key?(estado)
      return estado if ESTADOS.value?(estado)

      raise ArgumentError, "Estado de lectura no valido: #{estado.inspect}"
    end

    def validar_obligatorio(valor, campo:)
      raise ArgumentError, "El campo #{campo} no puede estar vacío" if valor.nil? || valor.empty?

      valor
    end

    def validar_autores(lista)
      raise ArgumentError, "El libro debe tener al menos un autor" if lista.empty?

      lista
    end
  end
end