# encoding: ASCII-8BIT

module Database::Proxy
class << self

	#	alter_table(table_name, **args)
	#		Description: this method is an abstraction of the SQLite3 `ALTER TABLE` statement; as yet, it does not
	#			support all forms of the statement
	#		Returns: nil
	#		Parameters:
	#			table_name : <symbol> -- the name of the operand table
	#			keyword arguments should take one of the following forms:
	#				for the `ALTER TABLE <table name> RENAME TO <new table name>` form:
	#					rename_to : <symbol> -- the new name for the table
	#				for the `ALTER TABLE <table name> RENAME COLUMN <column name> TO <new column name>` form:
	#					rename_column : <symbol> -- the column that is to be renamed
	#					to : <symbol> -- the new name for the column
	#				for the `ALTER TABLE <table name> ADD COLUMN <column definition>` form:
	#					add_column : <symbol> -- the name of the new column
	#					[type] : <string-convertible> -- the declared type of the column
	#				for the `ALTER TABLE <table name> DROP COLUMN <column name>` form:
	#					drop_column : <symbol> -- the name of the column to be dropped

	def alter_table table_name, **args
		execute 'ALTER TABLE %s %s;' % [
			value(table_name),

			if args.has_key? :rename_to
				'RENAME TO %s' % value(args[:rename_to])

			elsif args.has_key? :rename_column
				'RENAME COLUMN %s TO %s' % value_map(args.values_at(:rename_column, :to))

			elsif args.has_key? :add_column
				'ADD COLUMN %s %s' % [
					value(args[:add_column]),
					if args.has_key? :type
						args[:type]
					else
						'TEXT'
					end
				]

			elsif args.has_key? :drop_column
				'DROP COLUMN %s' % value(args[:drop_column])
			end
		]

		nil
	end

end; end
