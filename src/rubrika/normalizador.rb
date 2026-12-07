# frozen_string_literal: true

module Rubrika
  module Normalizador
    module_function

    def limpiar_espacios(valor)
      return nil if valor.nil?

      texto = valor.to_s.strip.gsub(/\s+/, " ")
      texto.empty? ? nil : texto
    end

    def capitalizar_iniciales(valor)
      limpio = limpiar_espacios(valor)
      return nil if limpio.nil?

      limpio
        .split(" ")
        .map { |palabra| capitalizar_segmentos_guion(palabra) }
        .join(" ")
    end

    def normalizar_autores(autores)
      Array(autores).map do |autor|
        normalizado = {
          nombre: capitalizar_iniciales(autor[:nombre]),
          rol: capitalizar_iniciales(autor[:rol])
        }

        detalle = capitalizar_iniciales(autor[:detalle_rol])
        normalizado[:detalle_rol] = detalle unless detalle.nil?

        normalizado
      end
    end

    private_class_method def self.capitalizar_segmentos_guion(palabra)
      palabra
        .split("-")
        .map do |parte|
          next parte if parte.empty?

          parte[0].upcase + parte[1..]
        end
        .join("-")
    end
  end
end