# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def alter_table table_name, **args
		execute 'ALTER TABLE %s %s;' % [
			identifier(table_name),

			if args.include? :rename_to
				'RENAME TO %s' % identifier(args[:rename_to])

			elsif args.include? :rename_column
				'RENAME COLUMN %s TO %s' % [
					identifier(args[:rename_column]
					identifier(args[:to]
				]

			elsif args.include? :add_column
				'ADD COLUMN %s %s' % [
					identifier(args[:add_column]),
					args.include?(:type) ? args[:type] : 'TEXT'
				]

			elsif args.include? :drop_column
				'DROP COLUMN %s' % identifier(args[:drop_column])
			end
		]

		nil
	end

end; end
