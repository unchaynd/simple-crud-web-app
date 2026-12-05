# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def literal obj
		case
		when obj.instance_of?(Integer) or (obj.instance_of?(Float) and obj.finite?)
			obj.to_s

		when obj.instance_of? String
			"'%s'" % SQLite3::Database.quote(obj.bin).bin!

		when obj.instance_of? SQLite3::Blob
			"X'%s'" % obj.unpack1('H*').bin!

		when obj == nil
			'NULL'

		else
			literal(obj.to_s)
		end.bin!
	end

	def literals(*objects)
		objects.map{ literal(it) }
	end

	def identifier(name)
		if name.instance_of? Alpha
			'"%s"' % name.intern
		else
			name = name.to_s
			raise ArgumentError if name.match?(/["[^[:ascii:]&&[:print:]]]/)
			'"%s"' % name
		end
	end

	def identifiers(*names)
		names.map{ identifier(it) }
	end

end; end
