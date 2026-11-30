# encoding: ASCII-8BIT

require 'sqlite3'

# Note to self: The proxy is not responsible for quoting or dequoting identifiers.

module Database::Proxy
class << self

	def init file
		@conn ||= SQLite3::Database.new file
	end

	def immediate_transaction
		execute 'BEGIN IMMEDIATE TRANSACTION;'
		yield
		execute 'END TRANSACTION;'
	end

	def execute stmt
		if not @conn
			raise RuntimeError, 'no database connected'
		end
		@conn.execute stmt
	end

end; end
