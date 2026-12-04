# TODO/GOTCHA: The current mechanism for avoiding name-trampling when renaming columns makes it so that problems can
# arise in certain cases where the new name for a column starts with the '^' character. This character is filtered out
# by the quoting scheme, so, under nominal operation, it shouldn't cause any issues for the end user, but it is
# something to keep in mind when writing internal code. I'm bitterly frustrated at myself for not being intelligent
# enough to come up with a better solution within a reasonable timeframe.

module Database
class << self

	# TODO: I think I could make this a bit less clunky by implementing it as a monad.
	def change_columns table, **args
		column_specs = get_column_specs(table)
		Proxy.immediate_transaction do
			%i{ delete change rename create permute }.each do |action|
				next if not args.include? action
				send :"#{action}_columns", table, args[action], column_specs
				update_column_specs_in_schema(table, column_specs)
			end
		end
		nil
	end

	def rename_table table, new_name
		Proxy.alter_table table, rename_to: new_name
		Proxy.update Schema, set: { name: new_name }, where: [ '%s IS %s', :name, table ]
		nil
	end

end; end
