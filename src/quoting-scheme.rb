def define_quoting_scheme(to_quote:, to_dequote:)

	%i{ quote dequote }.each do |func_name|
		spec = binding.local_variable_get :"to_#{func_name}"

		regexp = spec[:replace]

		## TODO: I want to allow nullary lambdas to be used, but unfortunately they don't work with String#gsub, so I'm
		## doing this "wrapping" when necessary. There might be a cleaner solution.
		passed_proc = spec[:with].to_proc
		gsub_proc = (passed_proc.lambda? and passed_proc.arity.zero?) ? ->(x) { passed_proc[] } : passed_proc

		core = -> { it.gsub(regexp, &gsub_proc) }
		func_proc = -> { it.instance_of?(Symbol) ? core[it.to_s.bin!].to_sym : core[it.bin] }
		define_method(func_name, &func_proc)

		func_method =
			if self.kind_of? Module
				if singleton_class?
					attached_object.method func_name
				else
					instance_method func_name
				end
			else
				method func_name
			end

		define_method :"#{func_name}_hash" do |hash, *keys|
			hash.dup.tap do |new_hash|
				keys.each do |key|
					new_hash[key] = func_method[new_hash[key]]
				end
			end
		end

		define_method :"#{func_name}_map" { it.map(&func_method) }
	end

end
