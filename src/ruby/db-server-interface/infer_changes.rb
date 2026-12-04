module Database
class << self

	#TODO: This is the a Server concern
	private

	def infer_table_update_operations(table_name, diff)
		operations = Hash.new { |hash, key| hash[key] = {} }

		if diff.has_key?(:update_table_name)
			operations[:schema_entry][:name] = diff[:update_table_name]
		end

		if not diff.has_key? :columns
			operations.default_proc = nil
			return operations
		end

		current_cols_schema = read_columnar_schema(table_name)
		keep = Set[]
		create = []

		diff[:columns].each do |directive, name, arguments|
			if directive == :create
				create << name
				operations[schema][name] = arguments&.has_key?(:type) ? arguments[:type] : DefaultType
				next
			end

			next if directive != :keep
			keep << name

			if arguments.nil?
				final_columnar[name] = current_columnar[name]
				next
			end

			operations[:update_columns][name] = arguments if arguments.any?
			final_columnar.store(
				arguments.has_key?(:name) ? arguments[:name] : name,
				arguments.has_key?(:type) ? arguments[:type] : current_columnar[name]
			)
		end

		current_column_names = current_columnar.keys

		if current_column_names != final_columnar.keys
				or current_columnar.values != final_columnar.values
			operations[:update_columnar_schema] = final_columnar.map{ '%s:%s' % it }.join(' ')
		end

		if current_column_names.any? { not keep.include? it }
			operations[:destroy_columns] = current_column_names.reject { keep.include? it }
		end

		operations[:create_columns] = new if new.any?

		operations.default_proc = nil
		operations
	end

end; end
