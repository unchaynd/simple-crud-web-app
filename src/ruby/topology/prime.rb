# encoding: ASCII-8BIT

# It's tough to perfectly describe exactly how `PrimeType` and its "operational extension" work. But here is at least a
# rough explanation.

# `PrimeType` is a type constructor. As a Ruby class, it doesn't construct *instances* of itself like normal Ruby
# classes do. Instead, it constructs *subclasses* of itself, and the *subclasses* construct instances of themselves
# like normal Ruby classes do. So, `PrimeType` is kind of a "higher-order" Ruby class, as it were.

# The idea is that the classes constructed by `PrimeType` can act as Ruby "handles" for the types that scalars and axes
# in the database are designated as having. And then the *instances* of these classes can be the Ruby representations of
# database scalars.

class PrimeType

	def self.new(name:, binds_to:, sql_literal_type:, decode:, to_literal:, convert_to:, transcode:)

		# (`::const_defined` should catch type/argument errors for the `name` parameter.)
		raise NameError if const_defined?(name, false)
		name = name.to_sym if name.instance_of? String

		raise TypeError if not binds_to.instance_of? Class
		raise TypeError if not (sql_literal_type.instance_of?(Class) and sql_literal_type.superclass == Literal)

		proc_check = -> { raise TypeError if not it.instance_of? Proc; raise ArgumentError if it.arity != 1 }
		proc_check[to_literal]
		proc_check[decode]
		(transcode, convert_to) = [transcode, convert_to].map do
			raise TypeError if not it.instance_of? Hash
			it.dup
				.transform_keys! { |key| key.instance_of?(Symbol) ? :"PrimeType::#{key}" : raise(TypeError) }
				.each_value(&proc_check)
		end

		Class.new(self) do
			singleton_class.attr_reader :binding_class, :sql_literal_type
			@binding_class = binds_to
			@sql_literal_type = sql_literal_type

			def self.allocate = Class.instance_method(:allocate).unbind.bind_call(self)
			def self.new(value) = Class.instance_method(:new).unbind.bind_call(self)
			def self.extraction_class = @sql_literal_type.extraction_class

			singleton_class.define_method :transcode do |value, to:|
				raise TypeError if not (to.instance_of?(Class) and to.superclass == PrimeType)
				key = to.name.to_sym
				return new(value).convert_to(to).to_literal if not transcode.include? key
				transcode[key].call(value).tap { raise TypeError if not it.instance_of? to.sql_literal_type }
			end

			attr_reader :intern
			define_method :initialize do |value|
				raise TypeError if not value.instance_of? self.class.extraction_class
				@intern = decode[value].tap { raise TypeError if not it.instance_of? self.class.binding_class }.freeze
				freeze
			end

			define_method :to_literal do
				to_literal[@intern].tap { raise TypeError if not it.instance_of? self.class.sql_literal_type }
			end

			define_method :convert_to do |prime|
				raise TypeError if not (prime.instance_of?(Class) and prime.superclass == PrimeType)
				key = prime.name.to_sym
				raise NotImplementedError if not convert_to.include? key

				convert_to[key].call(@intern).tap { raise TypeError if not it.instance_of? prime }
			end

			def dup = super.freeze
			alias clone dup

			freeze

		end.then { const_set name, it }
	end

end
