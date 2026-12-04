# frozen_string_literal: true

require 'minitest/autorun'
require 'stringio'
require 'tempfile'
require_relative '../src/rubrika'

class CliAppTest < Minitest::Test
  def setup
    @tmpfile = Tempfile.new(['rubrika_cli_test', '.json'])
    @store = Rubrika::Storage::JsonStore.new(path: @tmpfile.path)
    @output = StringIO.new
  end

  def teardown
    @tmpfile.close
    @tmpfile.unlink
  end

  def construir_app(entrada)
    Rubrika::CLI::App.new(
      store: @store,
      input: StringIO.new(entrada),
      output: @output
    )
  end

  def test_listar_vacio_y_salir
    app = construir_app("1\n0\n")
    app.run

    assert_includes @output.string, 'No hay libros registrados.'
    assert_includes @output.string, '¡Hasta pronto!'
    assert_empty @store.cargar_datos
  end

  def test_agregar_libro_y_persistir_en_json
    entrada = "2\n1984\nGeorge Orwell\nDebolsillo\n1\n0\n"
    app = construir_app(entrada)
    app.run

    assert_includes @output.string, 'Libro agregado y guardado.'
    assert_includes @output.string, '1984 — George Orwell (Debolsillo) [sin_leer]'

    datos_guardados = @store.cargar_datos
    assert_equal 1, datos_guardados.size
    assert_equal '1984', datos_guardados.first[:titulo]
    assert_equal 'George Orwell', datos_guardados.first[:autor]
    assert_equal 'Debolsillo', datos_guardados.first[:editorial]
    assert_equal 'sin_leer', datos_guardados.first[:estado]
  end

  def test_agregar_libro_invalido_muestra_error_sin_romper_flujo
    entrada = "2\n   \nGeorge Orwell\nDebolsillo\n0\n"
    app = construir_app(entrada)
    app.run

    assert_includes @output.string, 'Error al agregar libro:'
    assert_includes @output.string, '¡Hasta pronto!'
    assert_empty @store.cargar_datos
  end

  def test_cambiar_estado_de_libro
    @store.guardar_datos([
      {
        titulo: 'Fahrenheit 451',
        autor: 'Ray Bradbury',
        editorial: 'De Bolsillo',
        estado: 'sin_leer'
      }
    ])

    entrada = "5\n1\n1\n0\n"
    app = construir_app(entrada)
    app.run

    assert_includes @output.string, 'Estado actualizado y guardado.'
    datos_guardados = @store.cargar_datos
    assert_equal 'leyendo', datos_guardados.first[:estado]
  end

  def test_eliminar_libro
    @store.guardar_datos([
      {
        titulo: 'Noches Blancas',
        autor: 'Fiodor Dostoyevski',
        editorial: 'Nordica Libros',
        estado: 'sin_leer'
      }
    ])

    entrada = "6\n1\n1\n0\n"
    app = construir_app(entrada)
    app.run

    assert_includes @output.string, 'Libro eliminado y guardado.'
    assert_includes @output.string, 'No hay libros registrados.'
    assert_empty @store.cargar_datos
  end

  def test_opcion_invalida_en_menu
    entrada = "99\n0\n"
    app = construir_app(entrada)
    app.run

    assert_includes @output.string, 'Opción no válida.'
    assert_includes @output.string, '¡Hasta pronto!'
  end
end