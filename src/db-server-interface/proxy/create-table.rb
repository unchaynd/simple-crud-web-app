module Database::Proxy
class << self

	## Usage:
	## name : <symbol> -- the name for the new table
	## columns : <non-empty array> -- the specifications for each column of the new table
	##     each element is a hash of the form:
	##         { name: <symbol>, [type]: <`#to_s` returns a valid SQLite3 type token> }
	def create_table name, columns
		execute 'CREATE TABLE %s (%s);' % [
			token(name),
			columns.map { |col| '%s %s' % [ token(col[:name]), col.has_key?(:type) ? col[:type] : 'TEXT' ] } * ', '
		]
	end

end; end
