# encoding: ASCII-8BIT

# Okay, so my head is spinning a little bit trying to understand this in terms of type theory, but if I am understanding
# everything correctly, I think that PrimeType is a type constructor that constructs those types of which data in the
# database are terms. As a Ruby object, PrimeType doesn't construct *instances* of itself like normal classes do.
# Instead, it constructs *subclasses* of itself. Then those subclasses construct instances of themselves. This requires
# that PrimeType override its own `::new` method on the subclasses of itself that it creates, so that those subclasses
# construct terms instead of recursively constructing subclasses of themselves.

class PrimeType

	attr_reader :intern

	def initialize(object) = raise NotImplementedError
	def encode(object) = raise NotImplementedError
	def convert(to:) = raise NotImplementedError
	def transcode(to:) = raise NotImplementedError

	def dup = self
	alias clone dup

class << self

	def extraction_class = raise NotImplementedError

	init_self = -> (binding_class, sql_literal_type, decode, to_literal, transcode, conversions) do
		class << self

			# FIXME: the subclass's `::new` needs to be defined here, otherwise it just inherits PrimeType's `::new`.

			attr_reader :binding_class, :sql_literal_type
			def extraction_class = @sql_literal_type.extraction_class

			def transcode(value, to:)
				raise TypeError if not (to.instance_of?(Class) and to.superclass == Abstraction)
				key = to.name.to_sym
				return new(value) .convert_to(to) .to_literal if not transcode.include? key

				transcode[key] .call(value) .tap { raise TypeError if not it.instance_of? prime_type.sql_literal_type }
			end
		end

		@binding_class = binding_class
		@sql_literal_type = sql_literal_type

		define_method :initialize do |value|
			raise TypeError if not value.instance_of? self.class.extraction_class
			@intern = decode[value] .tap { raise TypeError if not it.instance_of? self.class.binding_class } .freeze
			freeze
		end

		define_method :to_literal do
			encode[@intern].tap { raise TypeError if not it.instance_of? self.class.sql_literal_type }
		end

		define_method :convert_to do |prime_type|
			raise TypeError if not (prime_type.instance_of?(Class) and prime_type.superclass == Abstraction)
			key = prime_type.name.to_sym
			raise NotImplementedError if not conversions.include? key
			conversions[key] .call(@intern) .tap { raise TypeError if not it.instance_of? prime_type }
		end

		freeze
	end

	define_singleton_method :new do |name:, binds_to:, sql_literal_type:, decode:, to_literal:, transcode:, convert_to:|

		raise NameError if const_defined?(name, false) ## This method should catch type errors.
		name = name.to_sym if name.instance_of? String

		raise TypeError if not binds_to.instance_of? Class

		proc_check = -> do
			raise TypeError if not it.instance_of? Proc
			raise ArgumentError if it.arity != 1
		end

		proc_check[encode]
		proc_check[decode]

		raise TypeError if not (
			sql_literal_type.instance_of?(Class) and sql_literal_type.superclass == Literal::Abstraction )

		(transcode, convert_to) = [transcode, convert_to].map do
			raise TypeError if not it.instance_of? Hash
			it.dup
				.transform_keys! { |key| key.instance_of?(Symbol) ? :"PrimeType::#{key}" : raise(TypeError) }
				.each_value(&proc_check)
		end

		Class.new(self).then do
			it.class_exec(binds_to, sql_literal_type, decode, to_literal, transcode, convert_to, &init_self)
			const_set name, it
		end
	end

end; end
