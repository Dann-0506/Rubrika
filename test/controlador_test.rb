# frozen_string_literal: true

require "minitest/autorun"
require_relative "../src/rubrika"

class RepositorioFalso
  def initialize
    @libros = []
    @siguiente_id = 1
  end

  def consultar_libros
    @libros.dup
  end

  def guardar(libro)
    copia = Rubrika::Libro.new(
      id: @siguiente_id,
      titulo: libro.titulo,
      edicion: libro.edicion,
      editorial: libro.editorial,
      autores: libro.autores,
      estado: libro.estado
    )
    @siguiente_id += 1
    @libros << copia
    copia
  end

  def buscar_por_id(id)
    @libros.find { |l| l.id == id }
  end

  def actualizar(libro)
    idx = @libros.index { |l| l.id == libro.id }
    @libros[idx] = libro if idx
    libro
  end

  def eliminar(libro)
    @libros.reject! { |l| l.id == libro.id }
  end

  def buscar_por_titulo(titulo)
    @libros.select { |l| l.titulo.downcase.include?(titulo.downcase) }
  end

  def buscar_por_autor(autor)
    @libros.select do |l|
      l.autores.any? { |a| a[:nombre].downcase.include?(autor.downcase) }
    end
  end
end

class ControladorTest < Minitest::Test
  def setup
    @storage = Rubrika::Storage::SqliteStorage.new(":memory:")
    @controlador = Rubrika::Controlador.new(db: @storage)
  end

  def teardown
    @controlador.cerrar_db
  end

  def test_registrar_y_listar
    res = @controlador.registrar(
      titulo: "Noches Blancas",
      edicion: "Primera edición",
      editorial: "Nórdica Libros",
      autores: [
        { nombre: "Fiódor Dostoievski", rol: "Autor" },
        { nombre: "Nicolai Troshinsky", rol: "ilustrador" }
      ]
    )

    assert res[:ok]
    assert_equal :sin_empezar, res[:data].estado
    assert_equal "Ilustrador", res[:data].autores[1][:rol]

    listado = @controlador.listar
    assert listado[:ok]
    assert_equal 1, listado[:data].size
  end

  def test_registrar_falla_si_falta_editorial_o_autor
    sin_editorial = @controlador.registrar(
      titulo: "1984",
      editorial: "   ",
      autores: [{ nombre: "George Orwell", rol: "Autor" }]
    )
    refute sin_editorial[:ok]
    refute_empty sin_editorial[:message]

    sin_autores = @controlador.registrar(
      titulo: "1984",
      editorial: "Penguin Random House",
      autores: []
    )
    refute sin_autores[:ok]
    refute_empty sin_autores[:message]
  end

  def test_actualizar_estado_y_eliminar
    creado = @controlador.registrar(
      titulo: "1984",
      editorial: "Penguin Random House",
      autores: [{ nombre: "George Orwell", rol: "Autor" }]
    )[:data]

    actualizado = @controlador.actualizar_estado(id: creado.id, estado_nuevo: :terminado)
    assert actualizado[:ok]
    assert_equal :terminado, actualizado[:data].estado

    no_existe = @controlador.actualizar_estado(id: 999, estado_nuevo: :leyendo)
    refute no_existe[:ok]
    assert_equal "Libro no encontrado", no_existe[:message]

    eliminado = @controlador.eliminar(id: creado.id)
    assert eliminado[:ok]
    assert_equal "Libro eliminado correctamente", eliminado[:message]
  end

  def test_buscar_por_titulo_y_autor_con_entradas_vacias
    @controlador.registrar(
      titulo: "1984",
      editorial: "Penguin Random House",
      autores: [{ nombre: "George Orwell", rol: "Autor" }]
    )

    vacio_titulo = @controlador.buscar_por_titulo(titulo: "   ")
    refute vacio_titulo[:ok]

    vacio_autor = @controlador.buscar_por_autor(autor: "")
    refute vacio_autor[:ok]

    encontrado = @controlador.buscar_por_autor(autor: "Orwell")
    assert encontrado[:ok]
    assert_equal 1, encontrado[:data].size
  end

  def test_controlador_con_repositorio_inyectado
    ctrl_aislado = Rubrika::Controlador.new(repositorio: RepositorioFalso.new)
    res = ctrl_aislado.registrar(
      titulo: "El Proceso",
      editorial: "Alianza",
      autores: [{ nombre: "Franz Kafka", rol: "Autor" }]
    )

    assert res[:ok]
    assert_equal 1, res[:data].id
    assert_nil ctrl_aislado.cerrar_db
  end

  def test_editar_libro_persiste_cambios_y_mantiene_estado
    creado = @controlador.registrar(
      titulo: "Fahrenheit 451",
      edicion: "Primera edición",
      editorial: "Debolsillo",
      autores: [{ nombre: "Ray Bradbury", rol: "Autor" }]
    )[:data]
    @controlador.actualizar_estado(id: creado.id, estado_nuevo: :terminado)

    res = @controlador.editar(
      id: creado.id,
      titulo: "Fahrenheit 451",
      edicion: "Edición ilustrada",
      editorial: "Minotauro",
      autores: [
        { nombre: "Ray Bradbury", rol: "Autor" },
        { nombre: "Joe Mugnaini", rol: "Ilustrador" }
      ]
    )

    assert res[:ok]
    assert_equal "Edición Ilustrada", res[:data].edicion
    assert_equal "Minotauro", res[:data].editorial
    assert_equal 2, res[:data].autores.size
    assert_equal :terminado, res[:data].estado

    no_existe = @controlador.editar(id: 9999, titulo: "Otro")
    refute no_existe[:ok]
    assert_equal "Libro no encontrado", no_existe[:message]

    invalido = @controlador.editar(id: creado.id, titulo: "   ")
    refute invalido[:ok]
    refute_empty invalido[:message]
  end
end