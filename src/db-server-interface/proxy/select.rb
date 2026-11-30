module Database::Proxy
class << self

	#	select(*columns, from:, where: nil)
	#		Description: this method is an abstraction of the SQLite3 `SELECT` statement; as yet, it does not support
	#			all forms of the statement
	#		Returns: array
	#		Parameters:
	#			columns : <symbols> -- the names of the columns to be selected
	#				if no column names are passed, then all columns are to be selected (i.e., the special SQLite3 `*`
	#				expression is used in the underlying statement)
	#			from : <string-convertible> -- the content of the `FROM` clause
	#				a symbol argument is converted to an identifier token
	#			where : <array or string-convertible> -- the content of the `WHERE` clause (TODO: update this part)

	def select(*columns, from:, where: nil)

		execute 'SELECT %s FROM %s%s;' % [

			columns.empty? ? '*' : columns.token_map.list,
			from.instance_of?(Symbol) ? token(from) : from,

			if not where.nil?
				' WHERE %s' % case where
				when String then where
				when Array then where.first % token_map(where[1..-1])
				else token(where)
				end
			end
		]
	end
end; end
