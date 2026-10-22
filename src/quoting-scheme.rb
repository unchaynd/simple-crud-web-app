def define_quoting_scheme(to_quote: , to_dequote: )
	%i{ quote dequote }.each do |func_name|
		spec = binding.local_variable_get :"to_#{func_name}"
		regexp = spec[:replace]

		## TODO: This is to allow nullary lambdas to be used. There might be a cleaner solution.
		passed_proc = spec[:with].to_proc
		gsub_proc = if passed_proc.lambda? and passed_proc.arity == 0
			->(x){passed_proc[]}
		else
			passed_proc
		end

		core = -> { _1.b.gsub(regexp, &gsub_proc) }
		func_proc = -> { _1.instance_of?(Symbol) ? core[_1.to_s].to_sym : core[_1] }

		define_method(func_name, &func_proc)
		func_method = if self.kind_of? Module
			if singleton_class? then attached_object.method(func_name) else instance_method(func_name) end
		else
			 method(func_name)
		end

		define_method :"#{func_name}_hash" do |hash, *keys|
			hash.dup.tap { keys.each { hash[_1] = func_method[hash[_1]] } }
		end

		define_method(:"#{func_name}_array") {|a| a.map { func_method[_1] } }
	end
end
