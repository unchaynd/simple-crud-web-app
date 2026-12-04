# encoding: ASCII-8BIT
require_relative 'alpha'
require_relative 'prime'

Axis = Data.define(:name, :type) do

	def initialize(name:, type:)
		raise TypeError if not name.instance_of? Alpha
		if type.instance_of?(Class) and type.include?(Prime) and (not type.singleton_class?)
			super
		else
			raise TypeError
		end
	end

	def inspect
		'%p[ %s ]' % [ self.class, to_h.map{ '%s: %p' % it }.join(', ') ]
	end

	def to_s
		"#{name} : #{type}"
	end

end
