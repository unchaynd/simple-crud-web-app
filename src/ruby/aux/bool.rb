class Bool
	def native
	end
	def dup = self
	alias clone dup
	alias to_s inspect
	freeze
end

True = Bool.new
False = Bool.new

class << True
	def native = true
	freeze
end

class << False
	def native = false
	freeze
end

class << Bool
	def [](value)
		return True if true.equal? value
		return False if false.equal? value
		raise TypeError
	end

	undef allocate
	undef new
	freeze
end; end
