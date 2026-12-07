# encoding: ASCII-8BIT

require_relative '../quoting-scheme'

module Database

	SchemaName = -'[tables]'

	Types = {
		bool: -'Boolean', color: -'Color', int: -'Integer', real: -'Real Number', string: -'Text',
		date: -'Date', time: -'Time', datetime: -'Date & Time',
		email: -'Email', phone: -'Phone Number', url: -'URL', money: -'Money',
		file: -'File'
	}.freeze

	DefaultType = :string

	## If I were to update the `Types` hash so as to make the `DefaultType` value invalid, and if I were to forget to
	## update the `DefaultType` value accordingly, then depending on how the rest of the program works, some things
	## could go very wrong. This "guard" is here to prevent that scenario.
	if not Types.has_key? DefaultType
		raise RuntimeError 'Database::DefaultType is invalid'
	end

	module Proxy; end
	Dir.glob 'proxy/*.rb', base: __dir__ { |fname| require_relative fname }
end

class << Database
	define_quoting_scheme(
		to_quote:   { replace: /[^0-9a-zA-Z]/,   with: ->{ '_%.2X' % it.getbyte(0) } },
		to_dequote: { replace: /_([0-9A-F]{2})/, with: ->{ it[1..2].to_i(16).chr(Encoding::ASCII_8BIT) } }
	)

	def init file: '%s/database.db' % RootDir
		Proxy.init file
	end

	def table_names
		Proxy.select(:name, from: Schema).map { dequote _1.first }
	end

	Dir.glob '{aux,row,table}/*.rb', base: __dir__ { |fname| require_relative fname }
end
