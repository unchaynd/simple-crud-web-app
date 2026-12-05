# encoding: ASCII-8BIT

module StringAux
	refine String do
		def bin
			encoding == Encoding::BINARY ? self : b
		end

		def bin!
			Encoding::BINARY.then { encoding == it ? self : force_encoding(it) }
		end

		def to_sql
			("'%s'" % bin.gsub("'", "''").bin!).bin!
		end
	end
end
