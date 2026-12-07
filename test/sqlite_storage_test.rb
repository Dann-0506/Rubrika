# frozen_string_literal: true

require "minitest/autorun"
require_relative "../src/rubrika/storage/sqlite_storage"

class SqliteStorageTest < Minitest::Test
  def setup
    @storage = Rubrika::Storage::SqliteStorage.new(":memory:")
  end

  def teardown
    @storage.cerrar
  end

  def test_inicializa_tablas_y_version
    assert_equal 1, @storage.primer_valor("PRAGMA foreign_keys").to_i
    assert_equal 1, @storage.primer_valor("PRAGMA user_version").to_i

    tablas = @storage.ejecutar(
      "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name"
    ).map { |f| f["name"] }

    assert_includes tablas, "editoriales"
    assert_includes tablas, "libros"
    assert_includes tablas, "autores"
    assert_includes tablas, "autor_libros"
  end
end