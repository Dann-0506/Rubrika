# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../src/rubrika/libro'

class LibroTest < Minitest::Test
  def setup
    @libro = Rubrika::Libro.new(
      titulo: '1984     ',
      autor: '  George Orwell',
      editorial: 'Penguin Random House'
    )
  end

  def test_inicializacion_y_normalizacion
    assert_equal '1984', @libro.titulo
    assert_equal 'George Orwell', @libro.autor
    assert_equal 'Penguin Random House', @libro.editorial
    assert_equal :sin_leer, @libro.estado
  end

  def test_normalizar_texto_raise_argument_error
    assert_raises(ArgumentError) do
      Rubrika::Libro.new(titulo: '', autor: 'George Orwell', editorial: 'Penguin Random House')
    end

    assert_raises(ArgumentError) do
      Rubrika::Libro.new(titulo: '1984', autor: '', editorial: 'Penguin Random House')
    end

    assert_raises(ArgumentError) do
      Rubrika::Libro.new(titulo: '1984', autor: 'George Orwell', editorial: '')
    end
  end

  def test_transiciones_de_estado
    @libro.empezar_a_leer
    assert_equal :leyendo, @libro.estado

    @libro.abandonar
    assert_equal :abandonado, @libro.estado

    @libro.terminar
    assert_equal :terminado, @libro.estado
  end

  def test_to_h
    expected_hash = {
      titulo: '1984',
      autor: 'George Orwell',
      editorial: 'Penguin Random House',
      estado: :sin_leer
    }

    assert_equal expected_hash, @libro.to_h
  end

  def test_from_h
    %i[sin_leer leyendo abandonado terminado].each do |estado|
      hash = {
        titulo: '1984',
        autor: 'George Orwell',
        editorial: 'Penguin Random House',
        estado: estado
      }

      libro = Rubrika::Libro.from_h(hash)
      assert_equal '1984', libro.titulo
      assert_equal 'George Orwell', libro.autor
      assert_equal 'Penguin Random House', libro.editorial
      assert_equal estado, libro.estado
    end

    libro_desde_json = Rubrika::Libro.from_h(
      'titulo' => '1984',
      'autor' => 'George Orwell',
      'editorial' => 'Penguin Random House',
      'estado' => 'leyendo'
    )
    assert_equal :leyendo, libro_desde_json.estado

    libro_sin_estado = Rubrika::Libro.from_h(
      titulo: '1984',
      autor: 'George Orwell',
      editorial: 'Penguin Random House'
    )
    assert_equal :sin_leer, libro_sin_estado.estado

    assert_raises(ArgumentError) do
      Rubrika::Libro.from_h(titulo: '1984', autor: 'George Orwell', editorial: '')
    end

    assert_raises(ArgumentError) do
      Rubrika::Libro.from_h(titulo: '1984', autor: 'George Orwell', editorial: 'Penguin', estado: :invalido)
    end

    assert_raises(ArgumentError) do
      Rubrika::Libro.from_h(['1984', 'George Orwell', 'Penguin Random House', :sin_leer])
    end
  end
end