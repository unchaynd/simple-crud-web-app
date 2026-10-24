# encoding: ASCII-8BIT

require_relative '../quoting-scheme'

module Database
	Schema = -'[tables]'

	Types = {
		bool: -'Boolean', color: -'Color', int: -'Integer', real: -'Real Number', string: -'Text',
		date: -'Date', time: -'Time', datetime: -'Date & Time',
		email: -'Email', phone: -'Phone Number', url: -'URL', money: -'Money',
		file: -'File'
	}.freeze

	module Proxy; end
	Dir.glob 'proxy/*.rb', base: __dir__ { |fname| require_relative fname }
end

class << Database
	define_quoting_scheme(
		to_quote:   { replace: /[^0-9a-zA-Z]/,   with: ->{ '_%.2X' % _1.getbyte(0) } },
		to_dequote: { replace: /_([0-9A-F]{2})/, with: ->{ _1[1..2].to_i(16).chr(Encoding::ASCII_8BIT) } }
	)

	def init file: '%s/database.db' % RootDir
		Proxy.init file
	end

	def table_names
		Proxy.select(:name, from: Schema).map { dequote _1.first }
	end

	Dir.glob '{row,table}/*.rb', base: __dir__ { |fname| require_relative fname }
end
