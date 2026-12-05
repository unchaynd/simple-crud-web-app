# encoding: ASCII-8BIT
require_relative 'alpha'
require_relative 'prime'

require_relative '../aux/string'
using StringAux

require_relative '../aux/array'
using ArrayAux

Axis = Data.define(:name, :type) do

	def initialize(name:, type:)
		raise TypeError if not name.instance_of? Alpha
		raise TypeError if not type.instance_of? Prime
		super
	end

	def inspect
		'%p[ %s ]' % [ self.class, to_h.map{ '%s: %p' % it }.as_comma_list ]
	end

	def to_s
		"#{name} : #{type}"
	end

	def db_string
		format('%s:%s', name.db_string, type.db_string).bin!
	end

end
