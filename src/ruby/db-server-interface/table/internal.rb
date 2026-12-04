# encoding: ASCII-8BIT

module Database
class << self
	private


	def hash_to_column_specs_string(hash)
		hash.map{ |name, spec| "#{ name }:#{ spec[:type] }" }.join(' ')
	end


	def update_column_specs_in_schema(table, column_specs)
		Proxy.update( Schema, set: { columns: hash_to_column_specs_string(column_specs) },
			where: [ '%s IS %s', :name, table ] )
	end


	def delete_columns(table, columns, column_specs)
		columns.each do
			Proxy.alter_table table, drop_column: it
			column_specs.delete it
		end
	end


	def change_columns(table, changes, column_specs)
		changes.each do |name, changes|
			column_specs[name].update(changes)
		end
	end


	# TODO/GOTCHA: See note at beginning of table/update.rb
	def rename_columns(table, name_changes, column_specs)

		lifted_names = {}
		column_specs.each_key do |original|
			lifted_names[original] = :"^#{original}"
			Proxy.alter_table table, rename_column: original, to: lifted_names[original]
		end

		new_column_specs = {}
		lifted_names.each do |original, lifted|
			lowered =
				if name_changes.include? original
					name_changes[original]
				else
					original
				end
			new_column_specs[lowered] = column_specs[original]
			Proxy.alter_table table, rename_column: lifted, to: lowered
		end

		column_specs.replace(new_column_specs)
	end


	def create_columns(table, columns, column_specs)
		columns.each do |name, spec|
			Proxy.alter_table table, add_column: name
			column_specs[name] = spec
		end
	end


	def permute_columns(table, new_order, column_specs)
		new_column_specs = {}
		new_order.each do |name|
			new_column_specs[name] = column_specs[name]
		end
		column_specs.replace(new_column_specs)
	end


end; end
