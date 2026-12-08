# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

module Literal
class << self

	class Abstraction
		attr_reader :intern

		alias to_sql string
		alias to_s string

		def inspect = format('%p[%p]', self.class, @string)
		def dup = super.freeze
		alias clone dup


	end

	make_sql_literal_class = -> (extraction_class, &conversion) do
		Class.new do
			include Literal

			attr_reader :string
			alias to_sql string
			alias to_s string

			def inspect = format('%p[%p]', self.class, @string)
			def dup = super.freeze
			alias clone dup

			define_method :initialize do |object|
				@string = conversion[object].bin!.freeze
				freeze
			end

			class << self
				alias [] new
				define_singleton_method(:extraction_class) { extraction_class }
			end
		end
	end

	Integer = make_sql_literal_class.call(::Integer) do |n|
		raise TypeError if not n.instance_of? ::Integer
		# Strangely, `Integer#bit_length` returns *1 less than* the cardinality of bits that are required in order to
		# faithfully represent the receiver as a two's complement signed integer. One can think of the method as
		# returning the cardinality of the bits that are *less significant than the sign bit* in the shortest possible
		# two's complement representation of the receiver.
		raise RangeError if n.bit_length > 63
		n.to_s
	end

	Float = make_sql_literal_class.call(::Float) do |x|
		if x.instance_of? ::Float
			raise FloatDomainError if not x.finite?
		else
			raise TypeError unless x.instance_of? ::Integer
		end
		x.to_s
	end

	String = make_sql_literal_class.call(::String) do |str|
		raise TypeError if not str.instance_of? ::String
		"'%s'" % str.bin.gsub('\'', '\'\'')
	end

	Blob = make_sql_literal_class.call(::String) do |data|
		raise TypeError if not data.instance_of? ::String
		"x'%s'" % data.bin!.unpack1('H*').upcase!
	end

	Null = make_sql_literal_class.call(::NilClass) do |x|
		raise TypeError if not x.instance_of? NilClass
		'NULL'
	end

	def included = raise RuntimeError
end; end
