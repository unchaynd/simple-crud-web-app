# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

class Alpha
	attr_reader :intern

	def initialize name
		name =
			if name.instance_of?(Symbol) then name.to_s.bin!
			elsif name.instance_of?(String) then name.bin
			else raise TypeError
			end
		raise ArgumentError if name.empty?

		@intern = name .gsub(/[^0-9a-zA-Z]/) { '_%.2X' % it.getbyte(0) } .to_sym
		freeze
	end

	def dup = self
	alias clone dup

	def hash = @intern.hash
	def ==(other) = @intern == other.intern
	alias eql? ==

	def inspect = format('%p[%p]', Alpha, to_s)
	def to_s = @intern .to_s .bin! .gsub(/_[0-9A-F]{2}/) { it[1..2] .to_i(16) .chr(Encoding::BINARY) }

	def db_string = @intern.to_s.bin!
	def to_sql = format('"%s"', db_string).bin!

class << self
	alias [] new
end; end
