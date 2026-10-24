module Database; class << self

	def self.create_row table_name, row
		Proxy.insert_into quote(table_name), row
		nil
	end

end; end
