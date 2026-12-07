# frozen_string_literal: true

require "minitest/autorun"
require_relative "../src/rubrika/libro"
require_relative "../src/rubrika/repositorio"
require_relative "../src/rubrika/storage/sqlite_storage"

class RepositorioTest < Minitest::Test
  def setup
    @storage = Rubrika::Storage::SqliteStorage.new(":memory:")
    @repo = Rubrika::Repositorio.new(@storage)

    @libro_base = Rubrika::Libro.new(
      titulo: "1984",
      edicion: "Primera edición",
      editorial: "Penguin Random House",
      autores: [
        { nombre: "George Orwell", rol: "Autor" },
        { nombre: "Umberto Eco", rol: "Colaborador", detalle_rol: "Prólogo" },
        { nombre: "Thomas Pynchon", rol: "Colaborador", detalle_rol: "Epílogo" },
        { nombre: "Miguel Temprano García", rol: "Traductor" }
      ]
    )
  end

  def teardown
    @storage.cerrar
  end

  def test_guardar_y_buscar_por_id
    guardado = @repo.guardar(@libro_base)

    refute_nil guardado.id
    assert_equal "1984", guardado.titulo
    assert_equal "Primera Edición", guardado.edicion
    assert_equal "Penguin Random House", guardado.editorial
    assert_equal :sin_empezar, guardado.estado
    assert_equal 4, guardado.autores.size
    assert_equal "Prólogo", guardado.autores[1][:detalle_rol]

    recuperado = @repo.buscar_por_id(guardado.id)
    assert_equal guardado.id, recuperado.id
    assert_equal guardado.titulo, recuperado.titulo
    assert_equal guardado.autores, recuperado.autores
  end

  def test_reutiliza_editorial_y_autores_existentes
    primer = @repo.guardar(@libro_base)

    segundo = @repo.guardar(
      Rubrika::Libro.new(
        titulo: "Noches Blancas",
        editorial: "Penguin Random House",
        autores: [
          { nombre: "George Orwell", rol: "Autor" },
          { nombre: "Nicolai Troshinsky", rol: "Ilustrador" }
        ]
      )
    )

    refute_equal primer.id, segundo.id
    assert_equal 1, @storage.primer_valor("SELECT COUNT(*) FROM editoriales").to_i
    assert_equal 5, @storage.primer_valor("SELECT COUNT(*) FROM autores").to_i
  end

  def test_consultar_y_buscar_por_titulo_y_autor
    @repo.guardar(@libro_base)
    @repo.guardar(
      Rubrika::Libro.new(
        titulo: "Noches Blancas",
        editorial: "Nórdica Libros",
        autores: [{ nombre: "Fiódor Dostoievski", rol: "Autor" }]
      )
    )

    todos = @repo.consultar
    assert_equal 2, todos.size

    por_titulo = @repo.buscar_por_titulo("Noches")
    assert_equal 1, por_titulo.size
    assert_equal "Noches Blancas", por_titulo.first.titulo

    por_autor = @repo.buscar_por_autor("Orwell")
    assert_equal 1, por_autor.size
    assert_equal "1984", por_autor.first.titulo

    assert_empty @repo.buscar_por_titulo("Título Inexistente")
    assert_nil @repo.buscar_por_id(9999)
  end

  def test_actualizar_estado_y_eliminar_con_cascada
    guardado = @repo.guardar(@libro_base)
    guardado.cambiar_estado(:leyendo)

    actualizado = @repo.actualizar(guardado)
    assert_equal :leyendo, actualizado.estado
    assert_equal 1, actualizado.estado_codigo

    @repo.eliminar(actualizado)
    assert_nil @repo.buscar_por_id(guardado.id)

    relaciones_restantes = @storage.primer_valor(
      "SELECT COUNT(*) FROM autor_libros WHERE libro_id = ?",
      [guardado.id]
    ).to_i
    assert_equal 0, relaciones_restantes
  end
end