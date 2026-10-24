module Database::Proxy
class << self

	## Usage:
	## name : <symbol> -- the name of the table to be dropped
	def drop_table name
		execute 'DROP TABLE %s;' % token(name)
	end

end; end
