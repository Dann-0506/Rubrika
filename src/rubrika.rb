# frozen_string_literal: true

module Rubrika
end

require_relative 'rubrika/version'
require_relative 'rubrika/cli/banner'
require_relative 'rubrika/normalizador'
require_relative 'rubrika/storage/sqlite_storage'
require_relative 'rubrika/libro'
require_relative 'rubrika/repositorio'
require_relative 'rubrika/controlador'
require_relative 'rubrika/cli/app'