# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

module Database
class << self

	def destroy_space name
		execute( 'DELETE FROM %s WHERE "name" IS %s;',
			SchemaName.to_sql,
			name.db_string.to_sql
		)

		execute( 'DROP TABLE %s;',
			name.to_sql
		)

		nil
	end

end; end
