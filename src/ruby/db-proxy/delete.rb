# encoding: ASCII-8BIT

module Database::Proxy
class << self

	#	delete(from:, where: nil)
	#		Description: this method is an abstraction of the SQLite3 `DELETE` statement; as yet, it does not support
	#			all forms of the statement
	#		Returns: nil
	#		Parameters:
	#			from : <symbol> -- the name of the operand table
	#			where : <string-convertible> -- the content of the `WHERE` clause

	def delete(from:, where: nil)
		execute 'DELETE FROM %s%s;' % [
			value(from),
			where&.then { ' WHERE %s' % where }
		]

		nil
	end

end; end
