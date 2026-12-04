# encoding: ASCII-8BIT

module Database::Proxy
class << self

	#	create_table(name, column_specs)
	#		Description: this method is an abstraction of the SQLite3 `CREATE TABLE` statement; as yet, it does not
	#			support all forms of the statement
	#		Returns: nil
	#		Parameters:
	#			name : <symbol> -- the name for the new table
	#			column_specs : <non-empty array> -- the specifications for each column of the new table
	#				each element should be a hash of the form: { name: <symbol>, [type]: <string-convertible> }, where
	#				the value of the `type` entry represents the declared type of the column

	def create_table name, column_specs
		execute 'CREATE TABLE %s (%s);' % [
			value(name),

			columns.map do
				'%s %s' % [
					value(it[:name]),
					if it.has_key? :type
						it[:type]
					else
						'TEXT'
					end
				]
			end.join(', ')
		]

		nil
	end

end; end
