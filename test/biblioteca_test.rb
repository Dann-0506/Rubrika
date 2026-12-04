# frozen_string_literal: true

require 'minitest/autorun'
require_relative '../src/rubrika/biblioteca'
require_relative '../src/rubrika/libro'

class BibliotecaTest < Minitest::Test
  def setup
    @biblioteca_vacia = Rubrika::Biblioteca.new
    @biblioteca_inicializada = Rubrika::Biblioteca.new([
      Rubrika::Libro.new(
        titulo: '1984',
        autor: 'George Orwell',
        editorial: 'Penguin Random House'
      ),
      Rubrika::Libro.new(
        titulo: 'Fahrenheit 451',
        autor: 'Ray Bradbury',
        editorial: 'De Bolsillo'
      ),
      Rubrika::Libro.new(
        titulo: 'Noches Blancas',
        autor: 'Fiodor Dostoyevski',
        editorial: 'Nordica Libros'
      )
    ])
  end

  def test_inicializacion
    assert_empty @biblioteca_vacia.libros
    refute_empty @biblioteca_inicializada.libros
  end

  def test_agregar_libro
    libro_nuevo = Rubrika::Libro.new(
      titulo: 'Computer Networks',
      autor: 'Andrew S. Tanenbaum',
      editorial: 'Pearson Education'
    )

    @biblioteca_inicializada.agregar_libro(libro_nuevo)

    assert_includes @biblioteca_inicializada.libros, libro_nuevo
    assert_equal 4, @biblioteca_inicializada.libros.size
  end

  def test_eliminar_libro
    libro_a_eliminar = @biblioteca_inicializada.libros.first

    @biblioteca_inicializada.eliminar_libro(libro_a_eliminar)

    refute_includes @biblioteca_inicializada.libros, libro_a_eliminar
    assert_equal 2, @biblioteca_inicializada.libros.size
  end

  def test_buscar_libros_por_titulo
    resultados = @biblioteca_inicializada.buscar_libros_por_titulo('1984')
    assert_equal 1, resultados.size
    assert_equal '1984', resultados.first.titulo

    resultados = @biblioteca_inicializada.buscar_libros_por_titulo('Noches')
    assert_equal 1, resultados.size
    assert_equal 'Noches Blancas', resultados.first.titulo

    resultados = @biblioteca_inicializada.buscar_libros_por_titulo('fahrenheit')
    assert_equal 1, resultados.size
    assert_equal 'Fahrenheit 451', resultados.first.titulo

    resultados = @biblioteca_inicializada.buscar_libros_por_titulo('Metro 2033')
    assert_empty resultados
  end

  def test_buscar_libros_por_autor
    resultados = @biblioteca_inicializada.buscar_libros_por_autor('George Orwell')
    assert_equal 1, resultados.size
    assert_equal 'George Orwell', resultados.first.autor

    resultados = @biblioteca_inicializada.buscar_libros_por_autor('Bradbury')
    assert_equal 1, resultados.size
    assert_equal 'Ray Bradbury', resultados.first.autor

    resultados = @biblioteca_inicializada.buscar_libros_por_autor('dostoyevski')
    assert_equal 1, resultados.size
    assert_equal 'Fiodor Dostoyevski', resultados.first.autor

    resultados = @biblioteca_inicializada.buscar_libros_por_autor('Isaac Asimov')
    assert_empty resultados
  end

  def test_to_a
    array_de_hashes = @biblioteca_inicializada.to_a
    assert_equal 3, array_de_hashes.size

    assert_equal '1984', array_de_hashes[0][:titulo]
    assert_equal 'George Orwell', array_de_hashes[0][:autor]
    assert_equal 'Penguin Random House', array_de_hashes[0][:editorial]
    assert_equal :sin_leer, array_de_hashes[0][:estado]

    assert_equal 'Fahrenheit 451', array_de_hashes[1][:titulo]
    assert_equal 'Ray Bradbury', array_de_hashes[1][:autor]
    assert_equal 'De Bolsillo', array_de_hashes[1][:editorial]
    assert_equal :sin_leer, array_de_hashes[1][:estado]

    assert_equal 'Noches Blancas', array_de_hashes[2][:titulo]
    assert_equal 'Fiodor Dostoyevski', array_de_hashes[2][:autor]
    assert_equal 'Nordica Libros', array_de_hashes[2][:editorial]
    assert_equal :sin_leer, array_de_hashes[2][:estado]

    assert_empty @biblioteca_vacia.to_a
  end

  def test_from_a
    biblioteca_vacia = Rubrika::Biblioteca.from_a([])
    assert_instance_of Rubrika::Biblioteca, biblioteca_vacia
    assert_empty biblioteca_vacia.libros

    registros = [
      {
        titulo: '1984',
        autor: 'George Orwell',
        editorial: 'Penguin Random House',
        estado: 'leyendo'
      },
      {
        titulo: 'Noches Blancas',
        autor: 'Fiodor Dostoyevski',
        editorial: 'Nordica Libros',
        estado: :terminado
      }
    ]

    biblioteca = Rubrika::Biblioteca.from_a(registros)
    assert_instance_of Rubrika::Biblioteca, biblioteca
    assert_equal 2, biblioteca.libros.size
    assert biblioteca.libros.all? { |item| item.is_a?(Rubrika::Libro) }

    assert_equal '1984', biblioteca.libros[0].titulo
    assert_equal :leyendo, biblioteca.libros[0].estado

    assert_equal 'Noches Blancas', biblioteca.libros[1].titulo
    assert_equal :terminado, biblioteca.libros[1].estado

    assert_raises(ArgumentError) do
      Rubrika::Biblioteca.from_a({ titulo: '1984' })
    end
  end
end