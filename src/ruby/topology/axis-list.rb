# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

require_relative 'axis'

class AxisList < Hash

	def initialize(*axes)
		raise ArgumentError if axes.empty?
		index = 0
		# todo: figure out why past me didn't use #each_with_index here
		axes.each do |axis|
			raise TypeError if not axis.instance_of? Axis
			0.upto(index - 1) { |n| raise NameError if axis.name == axes[n].name }
			index += 1
			store(axis.name, axis)
		end
		freeze
	end

	def inspect
		"%p[\n\t%s\n]" % [ self.class, values.map(&:inspect).join(",\n\t") ]
	end

	def to_s
		values.map(&:to_s).join(' * ')
	end

	def db_string
		values.map(&:db_string).as_space_list.bin!
	end

	def without names
		raise TypeError if not names.instance_of? Array
		remainder = self.names
		names.each do
			raise TypeError if not it.instance_of? Alpha
			raise ArgumentError if not self.include? it
		end
		except(*names)
		
	end

	def transform(other)
	end

	def rename(name_changes)
	end

	def with(other)
	end

	def *(permutation)
	end

	alias - without
	alias | transform
	alias ^ rename
	alias + with
	alias * permute

class << self
	alias [] new
end; end
