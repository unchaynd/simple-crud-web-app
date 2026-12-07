module Immutable

class << self
	def included includer
		includer.undef_method :dup, :clone
	end
end
