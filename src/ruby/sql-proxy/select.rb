# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def select(*columns, from:, where: nil)
		execute 'SELECT %s FROM %s%s;' % [
			( columns.empty? ? '*' : identifier_map(columns).as_list ),
			( from.instance_of?(Alpha) ? identifier(from) : from ),
			clause('WHERE', where)
		]
	end

end; end
