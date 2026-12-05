# encoding: ASCII-8BIT

require 'sqlite3'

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

	def clause(keyword_str, expr)
		return '' if expr.nil?

		(' %s %s' % [
			keyword_str,

			if expr.instance_of? Array
				format(*expr)
			elsif expr.instance_of? String
				expr
			else
				expr.to_s
			end
		]).bin!
	end

end; end
