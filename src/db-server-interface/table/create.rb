module Database; class << self

	## Expects:
	##   - `tname` to be a symbol
	##   - `columns` to be an array of hashes, with each hash being of the form:
	##         { name: <symbol>, type: <member of Database::types.keys> }
	def create_table tname, columns
		Proxy.create_table(
			quote(tname),
			columns.map { '%s:%s' % [ quote(_1[:name]), _1[:type] ] }
		)
		nil
	end

end; end
