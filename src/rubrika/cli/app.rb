# frozen_string_literal: true

module Rubrika
  module CLI
    class App
      def initialize(store: Rubrika::Storage::JsonStore.new, input: $stdin, output: $stdout)
        @store = store
        @input = input
        @output = output
        @biblioteca = Rubrika::Biblioteca.from_a(@store.cargar_datos)
      end

      def run
        @output.puts Rubrika::CLI::Banner.display(output: @output) if defined?(Rubrika::CLI::Banner)
        loop do
          mostrar_menu
          opcion = leer_entrada('Elige una opción: ')

          case opcion
          when '1' then listar_libros
          when '2' then agregar_libro
          when '3' then buscar_por_titulo
          when '4' then buscar_por_autor
          when '5' then cambiar_estado_libro
          when '6' then eliminar_libro
          when '0'
            @store.guardar_datos(@biblioteca.to_a)
            @output.puts '¡Hasta pronto!'
            break
          else
            @output.puts 'Opción no válida.'
          end
        end
      end

      private

      def mostrar_menu
        @output.puts "\n--- Rubrika (v0.1 - Ebla) ---"
        @output.puts '1. Listar libros'
        @output.puts '2. Agregar libro'
        @output.puts '3. Buscar por título'
        @output.puts '4. Buscar por autor'
        @output.puts '5. Cambiar estado de lectura'
        @output.puts '6. Eliminar libro'
        @output.puts '0. Guardar y salir'
      end

      def leer_entrada(prompt)
        @output.print prompt
        @input.gets&.strip.to_s
      end

      def listar_libros
        if @biblioteca.libros.empty?
          @output.puts 'No hay libros registrados.'
          return
        end

        @biblioteca.libros.each_with_index do |libro, idx|
          @output.puts "#{idx + 1}. #{libro.titulo} — #{libro.autor} (#{libro.editorial}) [#{libro.estado}]"
        end
      end

      def agregar_libro
        titulo = leer_entrada('Título: ')
        autor = leer_entrada('Autor: ')
        editorial = leer_entrada('Editorial: ')

        libro = Rubrika::Libro.new(titulo: titulo, autor: autor, editorial: editorial)
        @biblioteca.agregar_libro(libro)
        @store.guardar_datos(@biblioteca.to_a)
        @output.puts 'Libro agregado y guardado.'
      rescue ArgumentError => e
        @output.puts "Error al agregar libro: #{e.message}"
      end

      def buscar_por_titulo
        termino = leer_entrada('Título a buscar: ')
        imprimir_resultados(@biblioteca.buscar_libros_por_titulo(termino))
      end

      def buscar_por_autor
        termino = leer_entrada('Autor a buscar: ')
        imprimir_resultados(@biblioteca.buscar_libros_por_autor(termino))
      end

      def imprimir_resultados(libros)
        if libros.empty?
          @output.puts 'Sin coincidencias.'
          return
        end

        libros.each do |libro|
          @output.puts "- #{libro.titulo} | #{libro.autor} | #{libro.estado}"
        end
      end

      def cambiar_estado_libro
        listar_libros
        return if @biblioteca.libros.empty?

        indice = leer_entrada('Número de libro: ').to_i - 1
        libro = @biblioteca.libros[indice]
        unless libro
          @output.puts 'Libro no encontrado.'
          return
        end

        @output.puts 'Estado: 1) Leyendo  2) Abandonado  3) Terminado'
        case leer_entrada('Elige estado: ')
        when '1' then libro.empezar_a_leer
        when '2' then libro.abandonar
        when '3' then libro.terminar
        else
          @output.puts 'Estado no válido.'
          return
        end

        @store.guardar_datos(@biblioteca.to_a)
        @output.puts 'Estado actualizado y guardado.'
      end

      def eliminar_libro
        listar_libros
        return if @biblioteca.libros.empty?

        indice = leer_entrada('Número de libro a eliminar: ').to_i - 1
        libro = @biblioteca.libros[indice]
        unless libro
          @output.puts 'Libro no encontrado.'
          return
        end

        @biblioteca.eliminar_libro(libro)
        @store.guardar_datos(@biblioteca.to_a)
        @output.puts 'Libro eliminado y guardado.'
      end
    end
  end
end