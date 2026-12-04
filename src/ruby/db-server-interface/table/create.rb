module Database
class << self

	def create_table name, column_specs
		Proxy.create_table name, column_specs.keys
		Proxy.insert_into Schema, { name: name, columns: hash_to_column_specs_string(column_specs) }
		nil
	end

end; end
