# Note: I know that SQLite3 supports statements with variables/parameters (see page linked below), and one idea for
# future development of this project would be to make it use that functionality. For right now though, I'm just
# generating the statements completely on the Ruby side.
#
# 	https://www.sqlite.org/lang_expr.html#parameters

module Database
class << self

	axial_transformations = {
		remove: -> (list, obliviands) do
			{
				axis_list: list - obliviands,
				alter_table_thunk: -> (space_name) do
					obliviands.map { 'ALTER TABLE %s DROP COLUMN %s;' % [ space_name.to_sql, it.to_sql ] }.join(' ')
				end
			}
		end,

		transform: -> (list, transformations) do
			{ axis_list: list | transformations, sql_thunk: nil }
		end,

		rename: -> (list, changes) do
			old_names = list.keys
			{
				axis_list: list ^ changes,
				sql_thunk: -> (space_name) do
					lifted_names = {}

					lifting_statements = old_names.map do |old|
						lifted_names[old] = '^%s' % old.db_string
						'ALTER TABLE %s RENAME COLUMN %s TO "%s";' % [
							space_name.to_sql, old.to_sql, lifted_names[old] ]
					end

					lowering_statements = lifted_names.map do |old, lifted|
						'ALTER TABLE %s RENAME COLUMN "%s" TO %s;' % [
							space_name.to_sql, lifted,
							name_changes.include?(old) ? name_changes[old].to_sql : old.to_sql ]
					end

					lifting_statements + lowering_statements
				end
			}
		end,

		add: -> (list, additions) do
			{
				axis_list: list + additions,
				sql_thunk: -> (space_name) do
					additions.values.map do
						'ALTER TABLE %s ADD COLUMN %s TEXT;' % [ space_name.to_sql, it.name.to_sql ]
					end
				end,
			}
		end,

		permute: -> (list, permutation) do
			{ axis_list: list * permutation, sql_thunk: nil }
		end
	}

	define_singleton_method(:transform_space) do |space_name, remove: nil,
			transform: nil, rename: nil, add: nil, permute: nil|

		axis_list = axis_list_for(space_name)
		sql_thunk = []
		axial_transformations.each do |name, function|
			next if not args.include? name
			function[axis_list, args[name]] => { axis_list:, alter_table_thunk: }
			sql_thunk&.then { statements << sqlit }
		end

		# write schema entry

		return if sql_thunks.empty?

		sql_thunks.map{ it.call(space_name).join(' ') }.flatten.join(' ').then do
			immediate_transaction { execute it }
		end

		nil

	end

	def rename_table table, new_name
		Proxy.alter_table table, rename_to: new_name
		Proxy.update Schema, set: { name: new_name }, where: [ '%s IS %s', :name, table ]
		nil
	end

end; end
