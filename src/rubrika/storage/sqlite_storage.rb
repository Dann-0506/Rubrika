# frozen_string_literal: true

require "sqlite3"
require "fileutils"

module Rubrika
  module Storage
    class SqliteStorage
      MIGRACIONES = [
        <<~SQL
          CREATE TABLE IF NOT EXISTS editoriales (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL UNIQUE
          );

          CREATE TABLE IF NOT EXISTS libros (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            titulo TEXT NOT NULL,
            edicion TEXT,
            editorial_id INTEGER NOT NULL,
            estado INTEGER NOT NULL DEFAULT 0 CHECK (estado IN (0, 1, 2, 3)),
            FOREIGN KEY (editorial_id) REFERENCES editoriales(id)
          );

          CREATE TABLE IF NOT EXISTS autores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL UNIQUE
          );

          CREATE TABLE IF NOT EXISTS autor_libros (
            libro_id INTEGER NOT NULL,
            autor_id INTEGER NOT NULL,
            rol TEXT NOT NULL,
            detalle_rol TEXT,
            PRIMARY KEY (libro_id, autor_id, rol),
            FOREIGN KEY (libro_id) REFERENCES libros(id) ON DELETE CASCADE,
            FOREIGN KEY (autor_id) REFERENCES autores(id)
          );
        SQL
    ].freeze

      attr_reader :db

      def initialize(ruta = nil)
        limpia = ruta.to_s.strip
        ruta_efectiva = limpia.empty? ? "data/biblioteca.db" : limpia

        preparar_directorio(ruta_efectiva)

        @db = SQLite3::Database.new(ruta_efectiva)

        configurar_db
        migrar_db
      end

      def ejecutar(sql, param = [])
        @db.execute(sql, param)
      end

      def primer_valor(sql, param = [])
        @db.get_first_value(sql, param)
      end

      def primera_fila(sql, param = [])
        @db.get_first_row(sql, param)
      end

      def transaccion(&block)
        @db.transaction(&block)
      end

      def cerrar
        @db.close unless @db.closed?
      end

      private

      def preparar_directorio(ruta)
        return if ruta == ":memory:"

        dir = File.dirname(ruta)
        FileUtils.mkdir_p(dir) unless dir == "."
      end

      def configurar_db
        @db.results_as_hash = true
        @db.execute("PRAGMA foreign_keys = ON")
        @db.execute("PRAGMA busy_timeout = 5000")
        @db.execute("PRAGMA journal_mode = WAL")
      end

      def migrar_db
        version_actual = @db.get_first_value("PRAGMA user_version").to_i

        MIGRACIONES.each_with_index do |sql, indice|
          version_migracion = indice + 1
          next if version_migracion <= version_actual

          @db.transaction do
            @db.execute_batch(sql)
            @db.execute("PRAGMA user_version = #{version_migracion}")
          end
        end
      end
    end
  end
end