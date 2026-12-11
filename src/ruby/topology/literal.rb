# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

module SQLite3Literal
	attr_reader :intern

	alias to_sql intern
	alias to_s intern

	def inspect = format('%p[%p]', self.class, @intern)
	def dup = super.freeze
	alias clone dup

	def self.included(includer)
		class << includer
			alias [] new
			attr_reader :extraction_class
		end
		includer.freeze
	end
end

make_sqlite3_literal_class = -> (type_name:, extraction_class:, &conversion) do
	Class.new do
		@extraction_class = extraction_class
		define_method :initialize do
			@intern = conversion[it].bin!.freeze
			p @intern
			freeze
		end
		include SQLite3Literal
	end.then { Kernel.const_set :"#{name}Literal", it }
end


make_sqlite3_literal_class[ type_name: :Integer, extraction_class: Integer ] do |n|
	raise TypeError if not n.instance_of? Integer
	# Strangely, `Integer#bit_length` returns *1 less than* the cardinality of bits that are required in order
	# to faithfully represent the receiver as a two's complement signed integer. One can think of the method as
	# returning the cardinality of the bits that are *less significant than the sign bit* in the shortest
	# possible two's complement representation of the receiver.
	raise RangeError if n.bit_length > 63
	n.to_s
end

make_sqlite3_literal_class[ type_name: :Float, extraction_class: Float ] do |x|
	if x.instance_of? Float
		raise FloatDomainError if not x.finite?
	else
		raise TypeError unless x.instance_of? Integer
	end
	x.to_s
end

make_sqlite3_literal_class[ type_name: :String, extraction_class: String ] do |string|
	raise TypeError if not string.instance_of? String
	"'%s'" % string.bin.gsub('\'', '\'\'')
end

make_sqlite3_literal_class[ type_name: :Blob, extraction_class: String ] do |data|
	raise TypeError if not data.instance_of? String
	"x'%s'" % data.bin!.unpack1('H*').tap(&:upcase!)
end

make_sqlite3_literal_class[ type_name: :Null, extraction_class: NilClass ] do |x|
	raise TypeError if not x.instance_of? NilClass
	'NULL'
end


module SQLite3Literal
	def self.included(*) = raise(RuntimeError)
	freeze
end
