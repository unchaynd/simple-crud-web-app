module Database::Proxy
class << self

	## Usage:
	## from : <symbol> -- the name of the operand table
	## [where] : <`#to_s` returns a valid SQLite3 expression> -- the content of the `WHERE` clause
	def delete(from:, where: nil)
		execute 'DELETE FROM %s%s;' % [ token(from), (' WHERE %s' % where if where) ]
	end

end; end
