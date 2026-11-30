module Database
class << self

	def read_table table_name
		{ name: table_name, columns: read_columns(table_name), rows: read_rows(table_name) }
	end

	def read_rows table_name
		Proxy.select from: table_name
	end

	def read_columnar_schema table_name
		Proxy.select(:columns, from: Schema, where: ['%s IS %s', :name, table_name])
		.dig(0, 0)
		.split(' ')
		.map { it.split(':').map(&:to_sym) }
		.to_h
	end

end; end
