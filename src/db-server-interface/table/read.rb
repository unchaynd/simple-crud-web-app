module Database; class << self
	def self.read_table(...) = { columns: read_columns(...), rows: read_rows(...) }

	def self.read_rows(tname)
		Proxy.select from: quote(tname)
	end

	def self.read_columns(tname)
		read_columns_internal quote(tname)
	end

	def self.read_columns_internal(tname, format=:dequoted_hash)
		Proxy.select( :columns, from: Schema, where: '"name" IS %s' % Proxy.token(tname)).first.first.then do |unparsed|
			return unparsed if format == :unparsed
			unparsed.split(' ')

		end.then do |split|
			return split if format == :split
			split.map! { _1.split(':', 2) }
			split

		end.then do |string_arrays|
			return string_arrays if format == :string_arrays
			if format == :dequoted_string_arrays then return string_arrays.each { _1[0] = dequote _1[0] } end
			string_arrays.each { _1.map!(&:to_sym) }

		end.then do |symbol_arrays|
			return symbol_arrays if format == :symbol_arrays
			if format == :dequoted_symbol_arrays then return symbol_arrays.each { _1[0] = dequote _1[0] } end
			if format == :hash then return {}.tap { |hash| symbol_arrays.each { hash[_1] = {type: _2} } } end
			if format == :dequoted_hash
				return {}.tap { |hash| symbol_arrays.each { hash[dequote(_1)] = {type: _2} } }
			end
			symbol_arrays.map! { {name: _1.first, type: _1.last} }
			symbol_arrays

		end.then do |hashes|
			return hashes if format == :hashes
			if format == :dequoted_hashes then return hashes.each { _1[:name] = dequote _1[:name] } end
		end

		raise ArgumentError
	end


end; end
