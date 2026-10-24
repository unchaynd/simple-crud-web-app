# encoding: ASCII-8BIT

require 'sqlite3'

## Note to self: The proxy is not responsible for quoting or dequoting identifiers.
module Database::Proxy
class << self

	def init file
		@conn ||= SQLite3::Database.new file
	end

	def token obj
		case obj
		when String
			"'%s'" % SQLite3::Database.quote obj
		when Integer, Float  ## TODO: Make sure infinities, NaNs, etc. don't cause problems here. 
			obj.to_s
		when Symbol
			str = obj.to_s
			raise ArgumentError if str.include? '"'
			'"%s"' % str
		when Array  ## See note at bottom.
			## Expects the array to be a list of integers between 0 and 255 inclusive.
			"X'%s'" % obj.pack('C*').unpack1('H*').upcase
		when nil
			'NULL'
		else
			"'%s'" % SQLite3::Database.quote(obj.to_s)
		end
	end

	def token_map enum
		enum.map { token _1 }
	end

	def token_map! enum
		enum.map! { token _1 }
	end

	def token_series obj
		if obj.instance_of? Array
			token_map(obj) * ', '
		else
			token obj
		end
	end

	def immediate_transaction
		execute 'BEGIN IMMEDIATE TRANSACTION;'
		yield
		execute 'END TRANSACTION;'
	end

	private

	def execute stmt
		if not @conn
			raise RuntimeError, 'no database connected'
		end
		puts stmt
		@conn.execute stmt
	end

end; end

## Re: converting arrays to SQLite blob literals:
## I had my own idea for how to do this conversion, but it was kinda complicated. I looked into Ruby's packing methods,
## and at first it looked like calling `#pack` on the array with template `'C*'` was my answer, but I realized that that
## would create a string of the bytes themselves instead of a string of the corresponding hexdigits. I asked Grok, (typo
## included in quote) "Is there a builtin way in Ruby to convert an array of integers to a string, interpreting the
## integers as byte values, with each one being represented in the output string as a 2 hexadecimal digits?", and it
## explained this "pack-then-unpack" method ("method" in the colloquial sense). Grok claimed that it was the "idiomatic
## built-in way" of doing such a conversion. I'm not sure whether this actually is an established idiom in the Ruby
## community, or if Grok made it up. Idk how I feel about putting an AI-generated idea in my code. I figure this is more
## runtime-efficient than what I came up with though.
