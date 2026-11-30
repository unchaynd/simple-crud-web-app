# encoding: ASCII-8BIT

module Database::Proxy
class << self

	#	value(object)
	#		Description: attempts to (non-destructively) convert the argument to a string containing a SQLite3 value (or
	#				identifier token);
	#			- an integer is converted to an integer literal token
	#			- a finite float is converted to a floating-point literal token; other floats trigger an ArgumentError
	#			- a string is converted to a string literal token
	#			- a `SQLite3::Blob` is converted to a blob literal token
	#			- `nil` is converted to the `NULL` token
	#			- a symbol is converted to an identifier token, unless it contains the double quotation mark (0x22) or a
	#				character that is not an ASCII printable character, in which case an ArgumentError is raised
	#			- otherwise, the argument is converted to a string (via `#to_s`), and this method is called again (i.e.,
	#				recursively) on the result
	#		Returns: <string> -- the result of the conversion
	#		Parameters:
	#			object : <string-convertible> -- the object to be converted

	# Note: There are a whole bunch of calls to String#bin[!] in this code. Ruby's protocol for deciding what string
	# encodings to use in what contexts is deeply confusing to me, so I'm just playing it safe. It would be nice if
	# there were some way to prohibit the existence of any string that does not have the ASCII-8BIT encoding.
	def value object
		case

		when object.instance_of?(Integer) or (object.instance_of?(Float) and object.finite?)
			object.to_s

		when object.instance_of? String
			"'%s'" % SQLite3::Database.quote(object.bin).bin!

		when object.instance_of? SQLite3::Blob
			"X'%s'" % object.unpack1('H*').bin!

		when object == nil
			'NULL'

		when object.instance_of? Symbol
			object = object.to_s.bin!
			raise ArgumentError if object.match?(/["[^[:ascii:]&&[:print:]]]/)
			'"%s"' % object

		else
			value(object.to_s)

		end.bin!
	end

	def value_map enum
		enum.map { value(it) }
	end

	def values(*objects)
		value_map(objects)
	end

end; end
