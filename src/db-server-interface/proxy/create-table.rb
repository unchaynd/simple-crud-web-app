module Database::Proxy
class << self

	#	create_table(name, columns)
	#		Description: this method is an abstraction of the SQLite3 `CREATE TABLE` statement; as yet, it does not
	#			support all forms of the statement
	#		Returns: nil
	#		Parameters:
	#			name : <symbol> -- the name for the new table
	#			columns : <non-empty array> -- the specifications for each column of the new table
	#				each element should be a hash of the form: { name: <symbol>, [type]: <string-convertible> }, where
	#				the value of the `type` entry represents the declared type of the column

	def create_table name, columns
		execute 'CREATE TABLE %s (%s);' % [
			token(name),
			columns.map do
				'%s %s' % [ token(it[:name]), it.has_key?(:type) ? it[:type] : 'TEXT' ]
			end.list
		]
		nil
	end

end; end
