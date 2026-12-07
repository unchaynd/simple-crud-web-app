# encoding: ASCII-8BIT

# todo: I think it would ultimately be better make PrimeType be a type constructor rather than an abstract class. Maybe
# I can change it later on.

class PrimeType

	attr_reader :binding_class, :name, :sql_literal_type
	alias_method :to_s, :name
	alias_method :inspect, :name
	def extraction_class = @sql_literal_type.extraction_class

	def encode(object); raise NotImplementedError; end
	def decode(object); raise NotImplementedError; end
	def transcode(encoded_object, type); raise NotImplementedError; end

	undef clone
	undef dup

class << self
	undef allocate

	def new name:, binds_to:, sql_literal_type:, encode:, decode:, transcode:, convert:

		if name.instance_of? String
			name = name.to_sym
		else
			raise TypeError if not name.instance_of Symbol
		end
		raise NameError if not name.match?(/\A[A-Z][a-zA-Z0-9_]*\z/)
		raise NameError if const_defined? name

		raise TypeError if not binds_to.instance_of? Class
		raise ArgumentError if binds_to.singleton_class?

		raise TypeError if not encode.instance_of? Proc
		raise ArgumentError if encode.arity != 1

		raise TypeError if not decode.instance_of? Proc
		raise ArgumentError if decode.arity != 1

		raise TypeError if not sql_literal_type.instance_of? Class
		raise ArgumentError if not sql_literal_type.include? Literal

		->(type_name, proc) do
			raise TypeError if not type_name.instance_of Symbol
			raise ArgumentError if not type_name.match?(/\A[A-Z][a-zA-Z0-9_]*\z/)
			raise TypeError if not proc.instance_of Proc
			raise ArgumentError if proc.arity != 1
		end.then do |check|
			raise TypeError if not transcode.instance_of? Hash
			transcode.each(&check)
			raise TypeError if not convert.instance_of? Hash
			convert.each(&check)
		end

		const_set(name, super).instance_exec do
			@name = name
			@binding_class = binding_class
			@sql_literal_type = sql_literal_type

			define_method :encode do
				raise TypeError if not it.instance_of? @binding_class
				encode[it].tap { raise TypeError if not it.instance_of? @sql_literal_type }
			end

			define_method :decode do
				raise TypeError if not it.instance_of? self.extraction_class
				decode[it].tap { raise TypeError if not it.instance_of? @binding_class }
			end

			define_method :transcode do |extracted_object, to:|
				raise TypeError if not extracted_object.instance_of? self.extraction_class
				raise TypeError if not to.instance_of? PrimeType
				if transcode.include? to.name
					return transcode[to].call(extracted_object)
						.tap { raise TypeError if not it.instance_of? to.sql_literal_type }
				end
				self.decode(extracted_object) .then { self.convert it, to: to } .then { to.encode it }
			end

			define_method :convert do |operand, to:|
				raise TypeError if not operand.instance_of? @binding_class
				raise TypeError if not to.instance_of? PrimeType
				raise NotImplementedError if not convert.include? to.name
				convert[to].call(operand).tap { raise TypeError if not it.instance_of? to.binding_type }
			end

			freeze
		end
	end
end; end
