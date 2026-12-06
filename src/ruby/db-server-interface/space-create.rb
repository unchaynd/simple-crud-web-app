# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

module Database
class << self

	def create_space name, axes
		raise TypeError if not name.instance_of? Alpha
		raise TypeError if not axes.instance_of? AxisList

		execute( 'CREATE TABLE %s (%s);',
			name.to_sql,
			axes.keys.map{ '%s TEXT' % it.to_sql }.as_comma_list.bin!
		)

		execute( 'INSERT INTO %s ("name", "axes") VALUES (%s, %s);',
			SchemaName.to_sql,
			name.db_string.to_sql,
			axes.db_string.to_sql
		)

		nil
	end

end; end
