# encoding: ASCII-8BIT

## Note to self: The proxy is not responsible for quoting or dequoting anything.

module Database::Proxy; class << self

	def init
		if not @conn then @conn = SQLite3::Database.new('%s/../database.db' % __dir__) end
	end

	def execute stmt
		if not @conn then raise RuntimeError, 'no database connected' end
		puts stmt
		@conn.execute stmt
	end
	private :execute

	def token(obj)
		case obj
		when String then "'#{SQLite3::Database.quote obj}'"
		when Integer, Float then obj.to_s
		when Symbol
			str = obj.to_s
			raise ArgumentError if str.include? '"'
			'"%s"' % str
		when Array
			## I had my own idea for how to do this conversion, but it was kinda complicated. I looked into Ruby's
			## packing methods, and at first it looked like calling `#pack` on the array with template `'C*'` was my
			## answer, but I realized that that would create a string of the bytes themselves instead of a string of the
			## corresponding hexdigits. I asked Grok, (typo included in quote) "Is there a builtin way in Ruby to
			## convert an array of integers to a string, interpreting the integers as byte values, with each one being
			## represented in the output string as a 2 hexadecimal digits?", and it explained this "pack-then-unpack"
			## method ("method" in the colloquial sense). Grok claimed that it was the "idiomatic built-in way" of doing
			## such a conversion. I'm not sure whether this actually is an established idiom in the Ruby community, or
			## if Grok made it up. Idk how I feel about putting an AI-generated idea in my code. I figure this is more
			## runtime-efficient than what I came up with though.
			obj.each do
				raise TypeError if not _1.instance_of? Integer
				raise ArgumentError if _1.negative? or _1.bit_length > 8
			end
			"X'#{obj.pack('C*').unpack1('H*').upcase}'"
		when nil then "NULL"
		else "'#{SQLite3::Database.quote obj.to_s}'"
		end
	end

	def token_map(enum) = enum.map { token _1 }
	def token_map!(enum) = enum.map! { token _1 }
	def token_series(obj) = (obj.instance_of?(Array) ? token_map(obj) * ', ' : token obj)

	def select(*columns, **clauses)
		execute 'SELECT %s FROM %s%s;' % [
			columns.empty? ? '*' : token_series(columns),

			-> do
				if clauses.has_key? :from then return token_series clauses[:from] end
				clauses.each_pair do |param, arg|
					if (func_name = param[/(?<=\Afrom_).+/m]) then return '%s(%s)' % [func_name, token_series(arg)] end
				end
				raise ArgumentError
			end.call,

			(' WHERE %s' % clauses[:where] if clauses.has_key? :where)
		]
	end

	def delete(from: , where: nil)
		stmt = 'DELETE FROM %s' % id(from)
		stmt << (' WHERE %s' % where) if where
		execute "#{stmt};"
	end

	def create_table(tname, columns=nil, as_select: nil)
		if as_select
			execute 'CREATE TABLE %s AS SELECT %s;' * [ tname, id_map(as_select) * ', ' ]
		elsif columns and not columns.empty?
			execute 'CREATE TABLE %s (%s);' % [
				id(name),
				columns.map do
					if _1.instance_of? Hash
						'%s %s' % [ token(_1[:name]), (_1[:type] or 'TEXT') ]
					else
						'%s TEXT' % token(_1)
					end
				end.join(', ')
			]
		else
			raise ArgumentError
		end
	end

	def alter_table(tname, **args)
		execute 'ALTER TABLE %s %s;' % [
			token(tname),
			case
			when args.has_key?(:rename_to) then 'RENAME TO %s' % token(args[:rename_to])
			when args.has_key?(:rename_column)
				'RENAME COLUMN %s TO %s' % token_map(args.values_at(:rename_column, :to))
			when args.has_key?(:add_column) then 'ADD COLUMN %s %s' % [ token(args[:name]), (args[:type] or 'TEXT') ]
			when args.has_key?(:drop_column) then 'DROP COLUMN %s' % token(args[:drop_column])
			else raise ArgumentError
			end
		]
	end

	def drop_table(table_name) = @conn.execute 'DROP TABLE %s;' % id(table_name)

	def insert_into table_name , row
		execute ('INSERT INTO %s (%s) VALUES(%s);' % [
			id(table_name),
			id_map(row.keys) * ', ',
			literal_map(row.values) * ', '
		]).tap{p _1}
	end

	def immediate_transaction
		execute 'BEGIN IMMEDIATE TRANSACTION;'
		yield
		execute 'END TRANSACTION;'
	end

	## TODO: There may be some additional steps that would be appropriate here, as per
	## https://www.sqlite.org/lang_altertable.html#making_other_kinds_of_table_schema_changes .
	def permute_columns(tname, permutation)
		immediate_transaction do
			create_table '[new]', as_select: permutation, from: tname
			drop_table tname
			alter_table '[new]', rename_to: tname
		end
	end

end; end
