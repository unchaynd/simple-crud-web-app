module Database::Proxy; class << self
	def select(*columns, **clauses)
		execute 'SELECT %s FROM %s%s;' % [

			columns.empty? ? '*' : token_series(columns),

			if clauses.has_key?(:from)
				token_series clauses[:from]
			else
				## TODO: There is probably a much more elegant way to do this, using some advanced Ruby trickery.
				## Finding that way could make for a fun puzzle sometime.
				string = nil
				clauses.each do |key, val|
					break if (
						string = key.match(/\Afrom_(?!\z)/m)&.
							then { '%s(%s)' % [ _1.post_match, token_series(val) ] }
					)
				end
				string or (raise ArgumentError)
			end,

			(' WHERE %s' % clauses[:where] if clauses.has_key? :where)

		]
	end
end; end
