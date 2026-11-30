module Database
class << self

	def update_table table_name, diff

		operations = infer_table_update_operations(table_name, diff)
		Proxy.immediate_transaction do

			operations[:destroy_columns]&.each { Proxy.alter_table(table_name, drop_column: it) }

			operations[:update_columns]&.each do |name, changes|
				if changes.has_key? :name
					Proxy.alter_table(table_name, rename_column: name, to: changes[:name])
					name = changes[:name]
				end
				if changes.has_key? :type
					# TODO: Type changes
				end
			end

			operations[:create_columns]&.each { Proxy.alter_table(table_name, add_column: it) }

			new_schema_entry = {}

			if operations.has_key? :update_table_name
				Proxy.alter_table(table_name, rename_to: operations[:update_table_name])
				new_schema_entry[:name] = operations[:update_table_name]
			end

			if operations.has_key? :update_columnar_schema
				new_schema_entry[:columns] = operations[:update_columnar_schema]
			end

			Proxy.update(Schema, set: new_schema_entry, where: ['%s IS %s', :name, table_name]) if new_schema_entry.any?

		end

		nil
	end

end; end
