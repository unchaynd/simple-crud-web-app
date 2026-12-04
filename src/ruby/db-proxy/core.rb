# encoding: ASCII-8BIT

require 'sqlite3'

# Note to self: The proxy is not responsible for quoting or dequoting identifiers.

module Database::Proxy
class << self

	def init file
		return if not @conn.nil?
		@conn = SQLite3::Database.new file
	end

	def immediate_transaction
		execute 'BEGIN IMMEDIATE TRANSACTION;'
		yield
		execute 'END TRANSACTION;'
	end

	def execute stmt
		if @conn.nil?
			raise RuntimeError, 'no database connected'
		end
		@conn.execute stmt
	end

	private

	def where_clause(object)
		object&.then do
			' WHERE %s' % case it
			when String
				it
			when Array
				it.first % value_map(it[1..-1])
			else
				value(it)
			end
		end
	end

end; end
