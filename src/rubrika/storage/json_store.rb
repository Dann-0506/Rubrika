# frozen_string_literal: true

require 'json'
require 'fileutils'

module Rubrika
  module Storage
    class JsonStore
      
      def initialize(path: 'data/biblioteca.json')
        @path = path
      end

      def cargar_datos
        return [] unless File.exist?(@path)

        contenido = File.read(@path).strip
        return [] if contenido.empty?

        JSON.parse(contenido, symbolize_names: true)
      end

      def guardar_datos(datos)
        FileUtils.mkdir_p(File.dirname(@path))
        File.open(@path, 'w') do |file|
          file.write(JSON.pretty_generate(datos))
        end
      end
    end
  end
end