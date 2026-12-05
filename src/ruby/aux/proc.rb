# encoding: ASCII-8BIT

module ProcAux
	refine Proc do
		K = -> (x, y){ x }.curry

		def self.K(x)
			K[x]
		end
	end
end
