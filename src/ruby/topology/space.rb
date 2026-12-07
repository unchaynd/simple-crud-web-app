# encoding: ASCII-8BIT
require_relative 'alpha'
require_relative 'axis-list'

Space = ->(name, axes) do
	raise TypeError if not name.instance_of? Alpha
	raise TypeError if not axes.instance_of? AxisList

	Class.new(Hash) do
		instance_exec do
			alias construct_point new
			undef new
			alias [] construct_point

			define_singleton_method(:name) { name }
			define_singleton_method(:axes) { axes }

			inspect_str = "Space[\n\tname: %p,\n\taxes: %s\n]" % [ name, axes.inspect.gsub("\n", "\n\t") ]
			inspect_str.freeze
			define_singleton_method(:inspect) { inspect_str }

			to_s_str = "%s := Space(%s)" % [ name, axes ]
			to_s_str.freeze
			define_singleton_method(:to_s) { to_s_str }
		end

		undef clone
		undef dup

		define_method(:initialize) do |coords|
			# There is probably a more optimal way to do the type checking on `coords` here.
			if not coords.instance_of? Hash
				raise TypeError if not coords.respond_to? :to_h
				coords = coords.to_h
				raise TypeError if not coords.instance_of? Hash
			end
			coords.each do |axis_name, scalar|
				raise TypeError if not axis_name.instance_of? Alpha
				raise ArgumentError if not axes.include? axis_name
				raise TypeError if not scalar.instance_of? axes[axis_name].type
			end
			axes.each_key do |axis_name|
				raise ArgumentError if not coords.include? axis_name
				store axis_name, coords[axis_name]
			end
			freeze
		end

		define_method(:to_s) do
			'%s[ %s ]' % [ name, values.map(&:to_s).join(', ') ]
		end

		define_method(:inspect) do
			'%p[%s]' % [self.class, super()]
		end
		freeze
	end
end
