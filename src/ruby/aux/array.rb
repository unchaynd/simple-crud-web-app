# encoding: ASCII-8BIT

class Array
	def as_comma_list
		join ', '
	end

	def as_space_list
		join ' '
	end
end
