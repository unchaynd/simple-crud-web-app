# encoding: ASCII-8BIT

module Database
class << self

	def delete_row(row_name, in_table: )
		Proxy.delete from: in_table, where: [ '%s IS %s', :name, row_name ]
		nil
	end

end; end
