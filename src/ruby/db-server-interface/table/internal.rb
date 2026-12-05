# encoding: ASCII-8BIT

module Database
class << self
	private

	def remove_axes(space_name, axes)
		raise TypeError if not space_name.instance_of? Alpha
		raise TypeError if not axes.instance_of? AxisList

		axes.each do
			execute( 'ALTER TABLE %s DROP COLUMN %s;',
				space_name.to_sql,
				axis.name.to_sql
			)

			Proxy.alter_table table, drop_column: it
			column_specs.delete it
		end
	end


	def transform_axes(table, changes, column_specs)
		changes.each do |name, changes|
			column_specs[name].update(changes)
		end
	end

	def rename_axes(table, name_changes, column_specs)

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


	def add_axes(table, columns, column_specs)
		columns.each do |name, spec|
			Proxy.alter_table table, add_column: name
			column_specs[name] = spec
		end
	end


	def permute_axes(table, new_order, column_specs)
		new_column_specs = {}
		new_order.each do |name|
			new_column_specs[name] = column_specs[name]
		end
		column_specs.replace(new_column_specs)
	end


end; end
