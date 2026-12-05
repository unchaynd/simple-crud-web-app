# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

class Alpha
	attr_reader :intern

	def initialize(name)
		name = case
		when name.instance_of?(Symbol)
			name.to_s.bin!
		when name.instance_of?(String)
			name.bin
		else raise TypeError
		end
		raise ArgumentError if name.empty?

		@intern = name.gsub(/[^0-9a-zA-Z]/) { '_%.2X' % it.getbyte(0) }.to_sym
		freeze
	end

	def hash
		@intern.hash
	end

	def ==(other)
		@intern == other.intern
	end
	alias eql? ==

	def inspect
		'%p[%p]' % [ self.class, to_s ]
	end

	def to_s
		@intern.to_s.bin!.gsub(/_[0-9A-F]{2}/) do
			it[1..2]
				.to_i(16)
				.chr(Encoding::BINARY)
		end
	end

	def db_string
		@intern.to_s.bin!
	end

	def to_sql
		('"%s"' % db_string).bin!
	end

class << self
	alias [] new
end; end
