module Database::Proxy
class << self

	#	drop_table(name)
	#		Description: this method is an abstraction of the SQLite3 `DROP TABLE` statement; as yet, it does not
	#			support all forms of the statement
	#		Returns: nil
	#		Parameters:
	#			name : <symbol> -- the name of the table to be dropped

	def drop_table name
		execute 'DROP TABLE %s;' % token(name)
		nil
	end

end; end
