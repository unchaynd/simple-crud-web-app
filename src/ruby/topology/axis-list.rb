# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

require_relative 'axis'

class AxisList < Hash

	alias names keys
	alias each_name each_key
	alias any_with_name? include?

	alias axes values
	alias each_axis each_value
	alias include? has_value?

	def dup = self
	alias clone dup

	def initialize(*init_axes)
		raise ArgumentError if init_axes.empty?
		init_axes.each do
			raise TypeError if not it.instance_of? Axis
			raise ArgumentError if self.any_with_name? it.name
			self[it.name] = it
		end
		freeze
	end

	def inspect = "%p[\n\t%s\n]" % [ AxisList, axes.map(&:inspect).join(",\n\t") ]
	def to_s = axes.map(&:to_s).join(' * ')
	def db_string = axes.map(&:db_string).join(' ').bin!

	def hash = axes.hash
	def ==(other) = hash == other.hash
	alias eql? ==

	def except_for(xnames) = AxisList[ *axes.select { not xnames.include? it.name } ]
	alias - except_for

	def updated_with(other) = AxisList[ *axes.map{ other[it.name] or it } ]
	alias | updated_with

	def renamed_with(changes) = AxisList[
		*map { |name, axis| changes.include?(name) ? axis.renamed_as(changes[name]) : axis }
	]
	alias ^ renamed_with

	def concatenated_with(other) = AxisList[ *axes, *other.axes ]
	alias + concatenated_with

	def permuted_with(perm) = AxisList[ *(0...self.size).map{ |i| axes[perm[i]] } ]
	alias * permuted_with

class << self
	alias [] new
end; end
