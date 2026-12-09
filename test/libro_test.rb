# frozen_string_literal: true

require 'minitest/autorun'
require_relative "../src/rubrika"

class LibroTest < Minitest::Test
  def setup
    @libro_bd = Rubrika::Libro.new(
      id: 1,
      titulo: "1984",
      edicion: "Primera edición",
      editorial: "Penguin Random House",
      autores: [
        {
          nombre: "George Orwell",
          rol: "Autor"
        },
        {
          nombre: "Umberto Eco",
          rol: "Colaborador",
          detalle_rol: "Prólogo"
        },
        {
          nombre: "Thomas Pynchon",
          rol: "Colaborador",
          detalle_rol: "Epílogo"
        },
        {
          nombre: "Miguel Temprano García",
          rol: "Traductor"
        }
      ],
      estado: 0
    )
    @libro_app = Rubrika::Libro.new(
      titulo: "Noches Blancas",
      edicion: "Primera edición",
      editorial: "Nórdica Libros",
      autores: [
        {
          nombre: "Fiódor Dostoievski",
          rol: "Autor"
        },
        {
          nombre: "Nicolai Troshinsky",
          rol: "Ilustrador"
        },
        {
          nombre: "Marta Sánchez-Nieves",
          rol: "Traductor"
        }
      ],
      estado: :leyendo
    )
  end

  def test_atributos_y_estado_desde_bd
    assert_equal 1, @libro_bd.id
    assert_equal "1984", @libro_bd.titulo
    assert_equal "Primera Edición", @libro_bd.edicion
    assert_equal "Penguin Random House", @libro_bd.editorial
    assert_equal :sin_empezar, @libro_bd.estado
    assert_equal 0, @libro_bd.estado_codigo
    assert_equal 4, @libro_bd.autores.size
  end

  def test_atributos_y_normalizacion_desde_app
    assert_nil @libro_app.id
    assert_equal "Noches Blancas", @libro_app.titulo
    assert_equal "Primera Edición", @libro_app.edicion
    assert_equal "Nórdica Libros", @libro_app.editorial
    assert_equal :leyendo, @libro_app.estado
    assert_equal 1, @libro_app.estado_codigo

    assert_equal(
      [
        { nombre: "Fiódor Dostoievski", rol: "Autor" },
        { nombre: "Nicolai Troshinsky", rol: "Ilustrador" },
        { nombre: "Marta Sánchez-Nieves", rol: "Traductor" }
      ],
      @libro_app.autores
    )
  end

  def test_cambiar_estado_actualiza_simbolo_y_codigo
    @libro_app.cambiar_estado(:terminado)
    assert_equal :terminado, @libro_app.estado
    assert_equal 2, @libro_app.estado_codigo

    @libro_app.cambiar_estado(3)
    assert_equal :abandonado, @libro_app.estado
    assert_equal 3, @libro_app.estado_codigo
  end

  def test_validaciones_basicas
    assert_raises(ArgumentError) do
      Rubrika::Libro.new(titulo: "   ", editorial: "Nórdica Libros")
    end

    assert_raises(ArgumentError) do
      Rubrika::Libro.new(titulo: "1984", editorial: "")
    end

    assert_raises(ArgumentError) do
      @libro_app.cambiar_estado(:inexistente)
    end
  end

  def test_editar_parcialmente_conserva_estado_y_normaliza
  libro = Rubrika::Libro.new(
    id: 1,
    titulo: "1984",
    edicion: "Primera edición",
    editorial: "Penguin Random House",
    autores: [{ nombre: "George Orwell", rol: "Autor" }],
    estado: :leyendo
  )

  libro.editar(titulo: "  reb Rebelión en la granja  ", editorial: "  debolsillo ")

  assert_equal "Reb Rebelión En La Granja", libro.titulo
  assert_equal "Primera Edición", libro.edicion
  assert_equal "Debolsillo", libro.editorial
  assert_equal [{ nombre: "George Orwell", rol: "Autor" }], libro.autores
  assert_equal :leyendo, libro.estado
  end

  def test_editar_puede_quitar_edicion_y_reemplazar_autores
    libro = Rubrika::Libro.new(
      id: 2,
      titulo: "El Proceso",
      edicion: "Edición bolsillo",
      editorial: "Alianza",
      autores: [{ nombre: "Franz Kafka", rol: "Autor" }]
    )

    libro.editar(
      edicion: nil,
      autores: [{ nombre: "Franz Kafka", rol: "Colaborador", detalle_rol: "Notas" }]
    )

    assert_nil libro.edicion
    assert_equal [{ nombre: "Franz Kafka", rol: "Colaborador", detalle_rol: "Notas" }], libro.autores
  end

  def test_editar_rechaza_campos_obligatorios_vacios_o_sin_autores
    libro = Rubrika::Libro.new(
      titulo: "1984",
      editorial: "Penguin Random House",
      autores: [{ nombre: "George Orwell", rol: "Autor" }]
    )

    assert_raises(ArgumentError) { libro.editar(titulo: "   ") }
    assert_raises(ArgumentError) { libro.editar(editorial: "") }
    assert_raises(ArgumentError) { libro.editar(autores: []) }
    assert_equal "1984", libro.titulo
  end
end