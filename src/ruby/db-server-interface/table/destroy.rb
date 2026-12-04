module Database
class << self

	def destroy_table name
		Proxy.delete from: Schema, where: [ '%s IS %s', :name, name ]
		Proxy.drop_table name
		nil
	end

end; end
