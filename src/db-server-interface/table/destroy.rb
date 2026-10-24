module Database; class << self

	def self.destroy_table(tname)
		tname = quote tname
		Proxy.delete from: Schema, where: '%s IS %s' % [Proxy.id('name'), Proxy.literal(tname)]
		Proxy.drop_table tname
		nil
	end

end; end
