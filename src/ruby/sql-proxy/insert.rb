# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def insert_into table_name, row
		execute 'INSERT INTO %s (%s) VALUES(%s);' % [
			identifier(table_name),
			literal_map(row.keys).as_list,
			literal_map(row.values).as_list
		]

		nil
	end

end; end
