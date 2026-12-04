module Database
class << self

	def get_table table_name
		{ name: table_name, columns: get_column_specs(table_name), rows: get_rows(table_name) }
	end

	def get_rows table_name
		Proxy.select from: table_name
	end

	def get_column_specs table_name
		Hash.new.tap do |specs|
			Proxy.select(:columns, from: Schema, where: [ '%s IS %s', :name, table_name ])
			.dig(0, 0)
			.split(' ')
			.map! { it.split(':').map!(&:to_sym) }
			.each { specs[it.first] = {type: it.last} }
		end
	end

end; end
