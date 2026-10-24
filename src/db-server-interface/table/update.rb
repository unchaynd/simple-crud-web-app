module Database; class << self

	## TODO: See notes.md.
	## Note to self: `diff` should be a hash. If it has a `:name` key, the value should be a symbol. Any keys that
	## are symbols that start with `current ` represent columns in the unmodified table, and any keys that are
	## symbols that start with `new `  represent columns that are to be created. The values of these types of keys
	## are hashes that specify, respectively, the changes to be made to the current column or the arguments for the
	## creation of the new column.
	def self.update_table(tname, diff)
		tname = quote tname
		changes = infer_changes tname, diff

		Proxy.immediate_transaction do
			changes[:delete_cols].each { Proxy.alter_table tname, drop_column: _1 }

			changes[:update_cols].each_pair do |col, col_diff|
				if col_diff.has_key?(:name)
					Proxy.alter_table tname, rename_column: col, to: col_diff[:name]
					col = col_diff[:name]
				end
				if col_diff.has_key?(:type)
					convert_column(tname, col, col_diff[:type])
				end
			end

			changes[:create_cols].each { Proxy.alter_table tname, add_column: _1 }

			schema_update = {columns: changes[:new_col_schemas]}
			if changes[:new_table_name]
				Proxy.alter_table tname, rename_to: changes[:new_table_name]
				schema_update[:name] = changes[:new_table_name]
			end
			Proxy.update Schema, set: schema_update, where: '"name" IS %s' % token(tname)
		end
	end

	private

	## TODO: It would be nice if I could come up with a way to efficiently determine/specify changes to the list of
	## column schemas. There are many possible cases where the list doesn't need to be fully parsed. And if `diff` only
	## specifies a change in the table's name, then the list of column schemas doesn't need to be handled at all.
	def infer_changes(tname, diff)
		current_cols = read_columns_internal tname, :hash

		new_table_name = nil
		new_col_schemas = []
		delete_cols = current_cols.keys
		update_cols = Hash.new { |hash, key| hash[key] = {} }
		create_cols = []

		diff.each_pair do |diff_key, diff_value|
			if diff_key == :name
				quote(diff_value).then { new_table_name = _1 if _1 != tname }
				next
			end

			match = diff_key.match(/\A(current|new) (?!\z)/)
			next if match.nil?

			if match[1] == 'current'
				current_name = quote(match.post_match).to_sym
				if not current_cols.has_key?(current_name) then raise ArgumentError end
				delete_cols.delete(current_name)
				final_name = current_name
				if diff_value.has_key?(:name) and (new_name = quote(diff_value[:name])) != current_name
					update_cols[current_name][:name] = new_name
					final_name = new_name
				end
				final_type = current_cols[current_name][:type]
				if diff_value.has_key?(:type) and diff_value[:type] != final_type
					update_cols[current_name][:type] = diff_value[:type]
					final_type = diff_value[:type]
				end
				col_schemas << '%s:%s' % [final_name, final_type]
				next
			end

			next if match[1] != 'new'
			new_col_name = quote(match.post_match).to_sym
			create_cols << new_col_name
			col_schemas << '%s:%s' % [new_col_name, diff_value.has_key?(:type) ? diff_value[:type] : DefaultType]
		end

		update_cols.default_proc = nil
		new_col_schemas *= ' '
		{ new_table_name: , new_col_schemas: , delete_cols: , update_cols: , create_cols: }
	end

end; end
