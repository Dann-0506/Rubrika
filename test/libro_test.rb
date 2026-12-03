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
end