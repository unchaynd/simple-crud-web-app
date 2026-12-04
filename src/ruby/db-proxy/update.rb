# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def update(table_name, set:, where: nil)
		execute 'UPDATE %s SET %s%s;' % [
			value(table_name),
			set.map{ '%s = %s' % value_map(it) }.join(', '),
			where_clause(where)
		]

		nil
	end

end; end
