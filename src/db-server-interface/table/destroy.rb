module Database
class << self

	#	destroy_table(name)
	#		Description: obliviates a table
	#		Returns: nil
	#		Parameters:
	#			name : <symbol> -- the name of the obliviand table

	def destroy_table name
		Proxy.delete from: Schema, where: ['%s IS %s', :name, name]
		Proxy.drop_table name
		nil
	end

end; end
