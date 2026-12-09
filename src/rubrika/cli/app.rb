# frozen_string_literal: true

module Rubrika
  module CLI
    class App
      ESTADOS_MENU = {
        "1" => :leyendo,
        "2" => :terminado,
        "3" => :abandonado
      }.freeze

      def initialize(controlador: Rubrika::Controlador.new, input: $stdin, output: $stdout)
        @controlador = controlador
        @input = input
        @output = output
      end

      def run
        Banner.display(output: @output)

        loop do
          mostrar_menu
          opcion = leer_entrada("Elige una opción: ")

          case opcion
          when "1" then listar_libros
          when "2" then agregar_libro
          when "3" then buscar_por_titulo
          when "4" then buscar_por_autor
          when "5" then cambiar_estado_libro
          when "6" then editar_libro
          when "7" then eliminar_libro
          when "0"
            @controlador.cerrar_db
            @output.puts "¡Hasta pronto!"
            break
          else
            @output.puts "Opción no válida."
          end
        end
      end

      private

      def mostrar_menu
        @output.puts "--- Rubrika (#{Version.to_s} - Asurbanipal) ---"
        @output.puts "1. Listar libros"
        @output.puts "2. Agregar libro"
        @output.puts "3. Buscar por título"
        @output.puts "4. Buscar por autor"
        @output.puts "5. Cambiar estado de lectura"
        @output.puts "6. Editar libro"
        @output.puts "7. Eliminar libro"
        @output.puts "0. Salir"
      end

      def leer_entrada(prompt)
        @output.print prompt
        @input.gets&.strip.to_s
      end

      def leer_opcional(prompt)
        valor = leer_entrada(prompt)
        valor.empty? ? nil : valor
      end

      def leer_autores
        autores = []

        loop do
          nombre = leer_entrada("Nombre del participante: ")
          rol = leer_entrada("Rol (Autor, Traductor, Ilustrador, Colaborador): ")
          detalle_rol = leer_opcional("Detalle del rol (opcional): ")

          autor = { nombre: nombre, rol: rol }
          autor[:detalle_rol] = detalle_rol if detalle_rol
          autores << autor

          continuar = leer_entrada("¿Agregar otro participante? (s/N): ").downcase
          break unless %w[s si sí].include?(continuar)
        end

        autores
      end

      def listar_libros
        libros = obtener_libros_registrados
        return if libros.nil?

        if libros.empty?
          @output.puts "No hay libros registrados."
          return
        end

        imprimir_lista_numerada(libros)
      end

      def agregar_libro
        titulo = leer_entrada("Título: ")
        edicion = leer_opcional("Edición (opcional): ")
        editorial = leer_entrada("Editorial: ")
        autores = leer_autores

        res = @controlador.registrar(
          titulo: titulo,
          edicion: edicion,
          editorial: editorial,
          autores: autores
        )

        if res[:ok]
          @output.puts "Libro registrado: #{formatear_libro(res[:data])}"
        else
          @output.puts "Error al registrar libro: #{res[:message]}"
        end
      end

      def buscar_por_titulo
        termino = leer_entrada("Título a buscar: ")
        res = @controlador.buscar_por_titulo(titulo: termino)
        imprimir_resultado_busqueda(res)
      end

      def buscar_por_autor
        termino = leer_entrada("Autor a buscar: ")
        res = @controlador.buscar_por_autor(autor: termino)
        imprimir_resultado_busqueda(res)
      end

      def cambiar_estado_libro
        libros = obtener_libros_registrados
        return if libros.nil?

        if libros.empty?
          @output.puts "No hay libros registrados."
          return
        end

        libro = seleccionar_libro(libros, prompt: "Número de libro: ")
        unless libro
          @output.puts "Selección no válida."
          return
        end

        @output.puts "Estado: 1) Leyendo  2) Terminado  3) Abandonado"
        estado_nuevo = ESTADOS_MENU[leer_entrada("Elige estado: ")]
        unless estado_nuevo
          @output.puts "Estado no válido."
          return
        end

        res = @controlador.actualizar_estado(id: libro.id, estado_nuevo: estado_nuevo)
        if res[:ok]
          @output.puts "Estado actualizado: #{formatear_libro(res[:data])}"
        else
          @output.puts res[:message]
        end
      end

      def editar_libro
        libros = obtener_libros_registrados
        return if libros.nil? || libros.empty?

        libro = seleccionar_libro(libros, prompt: "Número de libro a editar: ")
        unless libro
          @output.puts "Selección no válida."
          return
        end

        titulo_entrada = leer_opcional("Título (#{libro.titulo} — Enter para mantener): ")
        edicion_actual = libro.edicion || "ninguna"
        edicion_entrada = leer_opcional("Edición (#{edicion_actual} — Enter para mantener, '-' para quitar): ")
        editorial_entrada = leer_opcional("Editorial (#{libro.editorial} — Enter para mantener): ")

        autores =
          if %w[s si sí].include?(leer_entrada("¿Modificar participantes? (s/N): ").downcase)
            leer_autores
          else
            libro.autores
          end

        edicion_final =
          case edicion_entrada
          when nil then libro.edicion
          when "-" then nil
          else edicion_entrada
          end

        res = @controlador.editar(
          id: libro.id,
          titulo: titulo_entrada || libro.titulo,
          edicion: edicion_final,
          editorial: editorial_entrada || libro.editorial,
          autores: autores
        )

        if res[:ok]
          @output.puts "Libro actualizado: #{formatear_libro(res[:data])}"
        else
          @output.puts "Error al editar libro: #{res[:message]}"
        end
      end

      def eliminar_libro
        libros = obtener_libros_registrados
        return if libros.nil?

        if libros.empty?
          @output.puts "No hay libros registrados."
          return
        end

        libro = seleccionar_libro(libros, prompt: "Número de libro a eliminar: ")
        unless libro
          @output.puts "Selección no válida."
          return
        end

        res = @controlador.eliminar(id: libro.id)
        @output.puts res[:message]
      end

      def obtener_libros_registrados
        res = @controlador.listar
        unless res[:ok]
          @output.puts "Error: #{res[:message]}"
          return nil
        end

        res[:data]
      end

      def imprimir_resultado_busqueda(res)
        unless res[:ok]
          @output.puts res[:message]
          return
        end

        imprimir_lista_numerada(res[:data])
      end

      def imprimir_lista_numerada(libros)
        libros.each_with_index do |libro, indice|
          @output.puts "#{indice + 1}. #{formatear_libro(libro)}"
        end
      end

      def seleccionar_libro(libros, prompt:)
        imprimir_lista_numerada(libros)
        entrada = leer_entrada(prompt)
        return nil unless entrada.match?(/\A\d+\z/)

        indice = entrada.to_i - 1
        return nil if indice.negative?

        libros[indice]
      end

      def formatear_libro(libro)
        autores_texto = libro.autores.map do |a|
          extra = a[:detalle_rol] ? " - #{a[:detalle_rol]}" : ""
          "#{a[:nombre]} (#{a[:rol]}#{extra})"
        end.join(", ")

        edicion_texto = libro.edicion ? " [#{libro.edicion}]" : ""
        "#{libro.titulo}#{edicion_texto} — #{autores_texto} | #{libro.editorial} | Estado: #{libro.estado}"
      end
    end
  end
end