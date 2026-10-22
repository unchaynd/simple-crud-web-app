# encoding: ASCII-8BIT

require_relative 'quoting-scheme'

## This is based on the `segment` rule in RFC 3986 section 3.3 ( https://www.rfc-editor.org/info/rfc3986#section-3.3 ).
module URIPathSegment; class << self

	define_quoting_scheme(
		to_quote: {
			replace: /[^a-zA-Z0-9\-._~!$&'()*+,;=@:]/,
			with: -> { '%%%.2X' % _1.getbyte(0) }
		},
		to_dequote: {
			replace: /%[0-9A-F]{2}/,
			with: -> { _1[1..2].to_i(16).chr(Encoding::ASCII_8BIT) }
		}
	)

end; end
