# frozen_string_literal: true

require 'minitest/autorun'
require 'tempfile'
require_relative '../src/rubrika/storage/json_store'

class JsonStoreTest < Minitest::Test
  def setup
    @tmpfile = Tempfile.new(['rubrika_test', '.json'])
    @store = Rubrika::Storage::JsonStore.new(path: @tmpfile.path)
  end

  def teardown
    @tmpfile.close
    @tmpfile.unlink
  end

  def test_cargar_datos_cuando_no_existe_el_archivo
    ruta_inexistente = File.join(Dir.tmpdir, "no_existe_#{rand(100_000)}.json")
    store = Rubrika::Storage::JsonStore.new(path: ruta_inexistente)

    assert_equal [], store.cargar_datos
  end

  def test_cargar_datos_cuando_el_archivo_esta_vacio
    File.write(@tmpfile.path, "   \n  ")

    assert_equal [], @store.cargar_datos
  end

  def test_guardar_y_cargar_datos_con_claves_simbolicas
    datos = [
      {
        titulo: '1984',
        autor: 'George Orwell',
        editorial: 'Penguin Random House',
        estado: :leyendo
      }
    ]

    @store.guardar_datos(datos)
    cargados = @store.cargar_datos

    assert_equal 1, cargados.size
    assert_equal '1984', cargados.first[:titulo]
    assert_equal 'George Orwell', cargados.first[:autor]
    assert_equal 'Penguin Random House', cargados.first[:editorial]
    assert_equal 'leyendo', cargados.first[:estado]
  end
end