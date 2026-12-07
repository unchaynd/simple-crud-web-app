# encoding: ASCII-8BIT



# `encode` and `decode` are not necessarily each other's inverse operation, but the following diagram should
# commute up to isomorphism:
#
#
#                         object                   encode               `Literal`
#                      that `encode`⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯→ Ruby
#                         accepts                                        object  
#                            ↑                                             ⏐
#                            ⏐                                             ⏐
#                            ⏐                                             ⏐
#                     decode ⏐                                             ⏐ <store to database>              
#                            ⏐                                             ⏐
#                            ⏐                                             ⏐
#                            ⏐                                             ↓
#                          value                                        SQLite3
#                       returned by ←⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯⎯ internal
#                       SQLite3 gem       <read from database>       representation


class PrimeType

	attr_reader :ruby_binding_class, :name
	def encode(object); raise NotImplementedError; end
	def decode(object); raise NotImplementedError; end
	def transcode(encoded_object, type); raise NotImplementedError; end

	undef clone
	undef dup

class << self

	undef allocate

	def new name:, binds_to:, sql_literal_type:, encode:, decode:, transcode:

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

		raise TypeError if not transcode.instance_of? Hash
		transcode.each do |type_name, proc|
			raise TypeError if not type_name.instance_of Symbol
			raise ArgumentError if not type_name.match?(/\A[A-Z][a-zA-Z0-9_]*\z/)

			raise TypeError if not proc.instance_of Proc
			raise ArgumentError if proc.arity != 1
		end

		const_set(name, super).instance_exec do
			attr_reader :name, :ruby_binding_class
			@name = name
			@ruby_binding_class = binds_to
			@sql_literal_type = sql_literal_type
			alias_method :to_s, :name
			alias_method :inspect, :name


			define_method :encode do
				raise TypeError if not it.instance_of? binds_to
				encode[it].tap { raise TypeError if not it.instance_of? sql_literal_type }.bin!
			end

			extraction_class = sql_literal_type.extraction_class
			define_method(:extraction_class) { extraction_class }

			define_method :decode do
				raise TypeError if not it.instance_of? sql_literal_type
				decode[it.bin].tap { raise TypeError if not it.instance_of? binds_to }
			end

			define_method :transcode do |encoded_object, to: |
				raise TypeError if not encoded_object.instance_of? extraction_class
				return encoded_object.dup if to == self

				raise TypeError if not to.instance_of? PrimeType
				raise NotImplementedError if not transcode.include? to

				transcode[to].call(encoded_object).tap { raise TypeError if not it.instance_of? String }.bin!
			end
			freeze
		end
	end
end; end
