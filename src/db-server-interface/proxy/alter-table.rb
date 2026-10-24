module Database::Proxy
class << self

	## Usage:
	## table_name : <symbol> -- the name of the operand table
	##
	## keyword arguments should be one of the following combinations:
	##
	##     rename_to : <symbol> -- the new name for the table
	##
	##     rename_column : <symbol> -- the column that is to be renamed
	##     to : <symbol> -- the new name for the column
	##
	##     add_column : <symbol> -- the name of the new column
	##     [type] : <`#to_s` returns a valid SQLite3 type token> -- the SQLite3 type for the new column
	##
	##     drop_column : <symbol> -- the name of the column to be dropped
	def alter_table table_name, **args

		execute 'ALTER TABLE %s %s;' % [
			token(table_name),

			if args.has_key? :rename_to
				if args.length > 1 then raise ArgumentError end
				'RENAME TO %s' % token(args[:rename_to])

			elsif args.has_key? :rename_column
				if args.length > 2 or not args.has_key?(:to) then raise ArgumentError end
				'RENAME COLUMN %s TO %s' % token_map(args.values_at(:rename_column, :to))

			elsif args.has_key? :add_column
				'ADD COLUMN %s %s' % [
					token(args[:add_column]),
					if args.has_key?(:type)
						if args.length > 2 then raise ArgumentError end
						args[:type]
					else
						if args.length > 1 then raise ArgumentError end
						'TEXT'
					end
				]

			elsif args.has_key? :drop_column
				if args.length > 1 then raise ArgumentError end
				'DROP COLUMN %s' % token(args[:drop_column])

			else
				raise ArgumentError
			end
		]
	end

end; end
