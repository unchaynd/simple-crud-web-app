# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def drop_table table_name
		execute 'DROP TABLE %s;' % identifier(table_name)
		nil
	end

end; end
