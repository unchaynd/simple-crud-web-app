
# `#bin` is somewhat similar to `#b`, but with the helpful difference that it only creates a copy of the receiver's
# bytes when that is the only non-destructive way to return a version of the receiver that has binary encoding.

# `#bin!` ensures that the receiver has binary encoding, mutating it if and only if necessary, and then returns the
# receiver.

# If a procedure needs to ensure that it is working with a binary string, but it doesn't "own" the string in question
# (e.g., if the string was passed as an argument by some external entity), the procedure can just call `bin` on it, and
# the copy operation that `#b` would uncondtitionally perform is only performed if necessary.

# On the other hand, if the procedure does "own" the string, then it can just call `bin!` on the string, and this
# ensures, without incurring any copying overhead, that the string has binary encoding. This means that the programmer
# doesn't need to put a big ol' ugly
#
#     `<string>.force_encoding(Encoding::BINARY) unless <string>.encoding == Encoding::BINARY`
#
# in their code.

module StringBin
	refine String do
		def bin
			encoding == Encoding::BINARY ? self : b
		end

		def bin!
			Encoding::BINARY.then { encoding == it ? self : force_encoding(it) }
		end
	end
end
