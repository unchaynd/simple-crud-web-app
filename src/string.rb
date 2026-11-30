class String
	def b!
		if encoding != Encoding::ASCII_8BIT then force_encoding Encoding::ASCII_8BIT end
		self
	end
end
