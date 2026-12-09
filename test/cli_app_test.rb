# frozen_string_literal: true

require "minitest/autorun"
require "stringio"
require_relative "../src/rubrika"

class CliAppTest < Minitest::Test
  def setup
    @controlador = Rubrika::Controlador.new(ruta_bd: ":memory:")
    @output = StringIO.new
  end

  def teardown
    @controlador.cerrar_db
  end

  def construir_app(entrada)
    Rubrika::CLI::App.new(
      controlador: @controlador,
      input: StringIO.new(entrada),
      output: @output
    )
  end

  def test_listar_vacio_y_salir
    app = construir_app("1\n0\n")
    app.run

    assert_includes @output.string, "No hay libros registrados."
    assert_includes @output.string, "¡Hasta pronto!"
  end

  def test_agregar_libro_con_multiples_participantes_y_persistir
    entrada = [
      "2",                     # Agregar libro
      "1984",                  # Título
      "Primera edición",       # Edición
      "Penguin Random House",  # Editorial
      "George Orwell",         # Participante 1: nombre
      "Autor",                 # Participante 1: rol
      "",                      # Participante 1: detalle_rol (vacío)
      "s",                     # ¿Agregar otro participante?
      "Umberto Eco",           # Participante 2: nombre
      "Colaborador",           # Participante 2: rol
      "Prólogo",               # Participante 2: detalle_rol
      "n",                     # ¿Agregar otro participante?
      "1",                     # Listar libros
      "0"                      # Salir
    ].join("\n") + "\n"

    app = construir_app(entrada)
    app.run

    assert_includes @output.string, "Libro registrado:"
    assert_includes @output.string,
                    "1. 1984 [Primera Edición] — George Orwell (Autor), Umberto Eco (Colaborador - Prólogo) | Penguin Random House | Estado: sin_empezar"
  end

  def test_agregar_libro_invalido_muestra_error_sin_romper_flujo
    entrada = [
      "2",             # Agregar libro
      "   ",           # Título vacío (inválido)
      "",              # Edición
      "Debolsillo",    # Editorial
      "George Orwell", # Participante: nombre
      "Autor",         # Participante: rol
      "",              # Participante: detalle_rol
      "n",             # No agregar más
      "0"              # Salir
    ].join("\n") + "\n"

    app = construir_app(entrada)
    app.run

    assert_includes @output.string, "Error al registrar libro:"
    assert_includes @output.string, "¡Hasta pronto!"
  end

  def test_buscar_por_titulo_y_autor
    @controlador.registrar(
      titulo: "Noches Blancas",
      editorial: "Nórdica Libros",
      autores: [{ nombre: "Fiódor Dostoievski", rol: "Autor" }]
    )

    entrada = [
      "3", "Noches",       # Buscar por título
      "4", "Dostoievski",  # Buscar por autor
      "3", "Inexistente",  # Búsqueda sin resultados
      "0"                  # Salir
    ].join("\n") + "\n"

    app = construir_app(entrada)
    app.run

    assert_includes @output.string, "1. Noches Blancas — Fiódor Dostoievski (Autor) | Nórdica Libros | Estado: sin_empezar"
    assert_includes @output.string, "No se encontraron libros con ese título"
  end

  def test_cambiar_estado_de_libro
    @controlador.registrar(
      titulo: "Fahrenheit 451",
      editorial: "Debolsillo",
      autores: [{ nombre: "Ray Bradbury", rol: "Autor" }]
    )

    app = construir_app("5\n1\n1\n0\n")
    app.run

    assert_includes @output.string, "Estado actualizado:"
  end

  def test_eliminar_libro_usa_numeracion_visual_independiente_del_id
    primero = @controlador.registrar(
      titulo: "Libro Uno",
      editorial: "Editorial A",
      autores: [{ nombre: "Autor A", rol: "Autor" }]
    )[:data]
    @controlador.registrar(
      titulo: "Libro Dos",
      editorial: "Editorial B",
      autores: [{ nombre: "Autor B", rol: "Autor" }]
    )

    @controlador.eliminar(id: primero.id)

    app = construir_app("7\n1\n1\n0\n")
    app.run

    assert_includes @output.string, "Libro eliminado correctamente"
    assert_includes @output.string, "No hay libros registrados."
  end

  def test_opcion_invalida_en_menu
    app = construir_app("99\n0\n")
    app.run

    assert_includes @output.string, "Opción no válida."
    assert_includes @output.string, "¡Hasta pronto!"
  end

  def test_editar_libro_por_numeracion_visual_y_mantener_campos
    @controlador.registrar(
      titulo: "Libro Uno",
      editorial: "Editorial A",
      autores: [{ nombre: "Autor A", rol: "Autor" }]
    )
    segundo = @controlador.registrar(
      titulo: "Libro Dos",
      edicion: "1ª edición",
      editorial: "Editorial B",
      autores: [{ nombre: "Autor B", rol: "Autor" }]
    )[:data]

    @controlador.eliminar(id: segundo.id - 1)

    entrada = ["6", "1", "", "-", "Editorial C", "n", "1", "0"].join("\n") + "\n"
    app = construir_app(entrada)
    app.run

    assert_includes @output.string, "Libro actualizado:"
    assert_includes @output.string, "1. Libro Dos — Autor B (Autor) | Editorial C | Estado: sin_empezar"
  end
end