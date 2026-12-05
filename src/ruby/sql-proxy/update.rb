# encoding: ASCII-8BIT

module Database::Statement
class << self

	def update(table_name, set:, where: nil)
		''
		execute 'UPDATE %s SET %s%s;' % [
			identifier(table_name),
			set.map do
				'%s = %s' % [ identifier(it.first), literal(it.last) ]
			end.as_list,
			clause('WHERE', where)
		]
		nil
	end

end; end
