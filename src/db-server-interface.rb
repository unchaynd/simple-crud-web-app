module Database
	Schema = -'[tables]'

	class << self
		define_quoting_scheme(
			to_quote: {
				replace: /[^0-9a-zA-Z]/,
				with: -> { '_%.2X' % _1.getbyte(0) }
			},
			to_dequote: {
				replace: /_([0-9A-F]{2})/,
				with: -> { _1[1..2].to_i(16).chr(Encoding::ASCII_8BIT) }
			}
		)
	end

	def self.table_names = Proxy.select('name', from: Schema).map { dequote _1.first }

	def self.create_table tname, columns
		Proxy.create_table(quote(tname), columns.map{ '%s:%s' % [quote(_1[:name]), _1[:type]] })
		nil
	end

	def self.create_column(tname, column_name)
		tname = quote tname
		column_name = quote column_name
		Proxy.alter_table tname, :add_column, { name: column_name }
	end

	def self.read_table(...) = { columns: read_columns(...), rows: read_rows(...) }

	def self.read_rows(tname)
		Proxy.select from: quote(tname)
	end

	def self.read_columns(tname)
		read_columns_internal quote(tname)
	end

	def self.read_columns_internal(tname, format=:hash_dequoted)
		dequote_schema = -> { [dequote(_1.first), _1.last] }
		Proxy.select( :columns, from: Schema, where: '"name" IS %s' % Proxy.token(tname)).first.first.then do
			return _1 if format == :unparsed
			_1.split(' ')
		end.then do
			return _1 if format == :schemas
			_1.map { _1.split(':', 2)
		end.then do
			return _1 if format == :strings
			return [dequote(_1.first), _1.last] if format == :strings_dequoted
			_1.map(&:to_sym)
		end.then do
			return _1 if format == :symbols
			return [dequote(_1.first), _1.last] if format == :symbols_dequoted
			{name: _1.first, type: _1.last}
		end.then do
			return _1 if format == :hash
			_1[:name] = dequote _1[:name]
			return _1 if format == :hash_dequoted
		end
		raise ArgumentError
	end

	## Hhhhh... I don't know if there is a clean way to make arbitrary changes to a SQLite table in Ruby.
	## TODO: Right now, the way I am handling the reordering of columns is to just change the order in the schema, the
	## idea being that when a row is requested by the server, I would have the proxy read it from the database file, and
	## then reorder the values to match the schema before yielding the row to the server. Of course, this would be
	## grossly inefficient if the server requests the same rows many times, and it could cause an annoying amount of
	## latency on the front end. I have a better idea that I may be able to implement eventually. I don't know if there
	## is a term for this kind of design pattern, but the basic idea is that, when the user reorders the columns, I
	## would start a background task that does something like this:
	##   - Create a new table with the columns in the new order.
	##   - For each row in the old table:
	##       - Read the row out of the database.
	##       - Reorder the values in the row to match the new column order.
	##       - Insert the reordered version of the row into the new table.
	##       - Delete the old row from the old table.
	##   - If a row needs to be read (e.g., because the user is trying to load a page):
	##       - If the row has been reordered, provide the reordered version of the row.
	##       - If not, prioritize that row in the reordering process.
	##   - When all of the rows have been reordered, drop the old table, and then rename the new table to have the old
	##     table's name.
	## The main "read-reorder-insert-delete" loop could operate on the table in chunks in order to reduce the number of
	## disk accesses. It would be important to prevent race conditions of course, and to make sure that, when the loop
	## gets interrupted, nothing gets mixed up, and the loop can go back to what it was doing without any problems.
	def self.update_table(tname, diff)
		tname = quote tname
		old_column_schemas = read_columns_internal(tname, :symbols)
		keep_list = []
		add_list = []
		column_changes = Hash.new { |hash, key| hash[key] = {} }
		new_column_schemas = diff[:columns].map do |cdiff|
			if cdiff.has_key? :original_ord
				if cdiff[:original_ord] >= old_column_schemas.length then raise ArgumentError end
				(old_name, old_type) = old_column_schemas[cdiff[:original_ord]]
				keep_list << old_name
				[
					if cdiff.has_key? :name
						quote(cdiff[:name]).tap { column_changes[old_name][:name] = _1 }
					else old_name
					end,

					if cdiff.has_key? :type
						cdiff[:type].tap { column_changes[old_name][:type] = [old_type, _1] }
					else old_type
					end
				]
			else
				if not cdiff.has_key?(:name) then raise ArgumentError end
				name = quote cdiff[:name]
				add_list << name
				[ name, cdiff.has_key?(:type) ? cdiff[:type] : DefaultType ]
			end
		end
		## https://www.sqlite.org/lang_altertable.html#making_other_kinds_of_table_schema_changes
		Proxy.immediate_transaction do  ## First delete, then transform, then add.
			old_column_schemas.each do
				name = _1.first
				if not keep_list.include?(name) then Proxy.alter_table(tname, drop_column: name) end
			end

			column_changes.each_pair do |old_name, changes|
				if changes.has_key? :name
					Proxy.alter_table tname, rename_column: old_name, to: changes[:name]
				end
				## TODO: Address type changes. For now I am just changing the column's type in the schema but leaving
				## its contents unchanged. I could make it so that the values are converted lazily, i.e., each value is
				## only converted when it is read; or I could make it so that the database converts them all here; or I
				## could do a sort of mixture, where the database works on converting them in the background,
				## but when an unconverted value needs to be read, it prioritizes that value, blocking until the
				## conversion of that value is finished; or I could make it configurable.
			end

			add_list.each do |name, type|
				Proxy.alter_table tname, add_column: name
			end

			## Update schema entry
		end
	end

	def self.destroy_table(tname)
		tname = quote tname
		Proxy.delete from: Schema, where: '%s = %s' % [Proxy.id('name'), Proxy.literal(tname)]
		Proxy.drop_table tname
		nil
	end

	def self.create_row tname, row
		Proxy.insert_into quote(tname), row
		nil
	end
end
