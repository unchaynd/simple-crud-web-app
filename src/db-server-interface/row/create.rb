module Database
class << self

	#	create_row(row, in_table:)
	#		Description: creates a row in the specified table
	#		Returns: nil
	#		Parameters:
	#			row : <hash> -- the row to be created
	#				`row` should have symbol keys, where each key is the unquoted name of a column in the operand table,
	#				and each key's associated value is the new row's value for that column
	#			in_table : <symbol> -- the unquoted name of the operand table

	def create_row row, in_table:
		Proxy.insert into: quote(in_table), (row.transform_keys { quote it })
		nil
	end

end; end
