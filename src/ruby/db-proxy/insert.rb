# encoding: ASCII-8BIT

module Database::Proxy
class << self

	#	insert_into(table_name, row)
	#		Description: this method is an abstraction of the SQLite3 `INSERT INTO` statement; as yet, it does not
	#			support all forms of the statement
	#		Returns: nil
	#		Parameters:
	#			table_name : <symbol> -- the name of the operand table
	#			row : <hash> -- the row to be inserted into the table
	#				`row` should have symbol keys, where each key is the name of a column in the operand table, and each
	#				key's associated value is the new row's value for that column.

	def insert_into table_name, row
		execute 'INSERT INTO %s (%s) VALUES(%s);' % [
			value(table_name),
			# TODO: There is probably a more optimal way to generate these two strings
			value_map(row.keys).join(', '),
			value_map(row.values).join(', ')
		]

		nil
	end

end; end
