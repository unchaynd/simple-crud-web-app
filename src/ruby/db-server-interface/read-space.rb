module Database
class << self

	def space_for name
		raise TypeError if not name.instance_of? Alpha
		Space[name, axis_list_for(name)]
	end

	def axis_list_for space_name
		raise TypeError if not space_name.instance_of? Alpha

		AxisList[*(
			execute( 'SELECT "axes" FROM %s WHERE "name" IS %s',
				SchemaName.to_sql,
				space_name.db_string.to_sql )
			.dig(0, 0)
			.split(' ')
			.map do
				(name_str, type_str) = it.split(':')
				Axis[ Alpha[name_str], Prime[type_str] ]
			end
		)]
	end

	def points_in space_name
		raise TypeError if not space_name.instance_of? Alpha

		space = space_for space_name
		execute('SELECT * FROM %s;', space_name.to_sql).map do
			space.construct_point(*it)
		end
	end

end; end
