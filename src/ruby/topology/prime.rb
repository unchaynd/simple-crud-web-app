# encoding: ASCII-8BIT
require_relative '../aux/proc'

module PrimeType
	attr_reader :intern
	def dup = super.freeze
	alias clone dup

class << self
	proc_filter = ->(obj) do
		return obj.to_proc if obj.instance_of? Symbol
		if obj.instance_of? Proc
			raise ArgumentError if obj.lamda? and not obj.parameters.any? { it.first in :req | :opt | :rest }
			return obj
		elsif obj.instance_of? Method
			raise ArgumentError if not obj.parameters.any? { it.first in :req | :opt | :rest }
			return obj
		elsif obj.instance_of? UnboundMethod
			raise ArgumentError if obj.parameters.any? { it.first in :keyreq | :req }
			return -> { obj.bind_call it }
		end
		raise TypeError
	end

	define_singleton_method :construct do |name:, binds_to:, sql_literal_type:,
			decode:, to_literal:, convert_to:, transcode_to:|

		raise NameError if const_defined?(name, false)
		name = name.to_sym if name.instance_of? String

		raise TypeError if not binds_to.instance_of? Class

		raise TypeError if not (sql_literal_type.instance_of?(Class) and sql_literal_type.include? SQLite3Literal)

		decode = proc_filter[decode]
		to_literal = proc_filter[to_literal]

		(transcode_to, convert_to) = [transcode_to, convert_to].map(&-> do
			raise TypeError if not it.instance_of? Hash
			it.dup
			.transform_keys! { |key| key.instance_of?(Symbol) ? :"PrimeType::#{key}" : raise(TypeError) }
			.transform_values!(&proc_filter)
		end)

		regular_included_method = method :included
		define_singleton_method(:included) { super() }
		Class.new do
			include PrimeType

			singleton_class.attr_reader :binding_class, :sql_literal_type
			@binding_class = binds_to
			@sql_literal_type = sql_literal_type
			def self.extraction_class = @sql_literal_type.extraction_class

			singleton_class.define_method :transcode_to do |value, to:|
				raise TypeError if not (to.instance_of?(Class) and to.include? PrimeType)
				key = to.name.to_sym
				return new(value).convert_to(to).to_literal if not transcode_to.include? key
				@sql_literal_type[ transcode_to[key][value] ]
			end

			define_method :initialize do |value|
				raise TypeError if not value.instance_of? self.class.extraction_class
				@intern = decode[value].tap { raise TypeError if not it.instance_of? self.class.binding_class }.freeze
				freeze
			end

			define_method :to_literal do
				to_literal[@intern].tap { raise TypeError if not it.instance_of? self.class.sql_literal_type }
			end

			# TODO: Currently, this operation takes a proc that returns an instance of `prime_type`'s extraction class.
			# That instance that the proc returns is passed to `prime_type`'s constructor method, which runs
			# `prime_type`'s `decode` proc on it. It would be nice if there were some way to allow the conversion proc
			# to construct the `prime_type` instance directly, while still prohibiting the construction of invalid
			# objects.
			define_method :convert_to do |prime_type|
				raise TypeError if not (prime_type.instance_of?(Class) and prime_type.include? PrimeType)
				return self if prime_type == self.class
				key = prime_type.name.to_sym
				raise NotImplementedError if not convert_to.include? key
				prime_type[ convert_to[key][@intern] ]
			end

			freeze
		ensure
			define_singleton_method :included, regular_included_method
		end.then { const_set name, it }
	end

	def included = raise(RuntimeError)
end; end
