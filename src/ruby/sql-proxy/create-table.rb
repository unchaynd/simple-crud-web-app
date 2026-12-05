# encoding: ASCII-8BIT
require_relative '../aux/array'

module Database::Proxy
class << self

	def create_table table_name, column_descriptors

		execute 'CREATE TABLE %s (%s);' % [
			identifier(table_name),

			columns_descriptors.map do
				'%s %s' % [
					identifier(it[:name]),
					it.include?(:type) ? it[:type] : 'TEXT'
				]
			end.as_list
		]

		nil
	end

end; end
