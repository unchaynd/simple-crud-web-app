module Database::Proxy; class << self
	def insert into:, row
		execute 'INSERT INTO %s (%s) VALUES(%s);' % [
			token(into),
			token_map(row.keys) * ', ',
			token_map(row.values) * ', '
		]
	end
end; end
