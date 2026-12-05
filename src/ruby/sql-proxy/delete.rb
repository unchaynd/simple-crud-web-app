# encoding: ASCII-8BIT

module Database::Proxy
class << self

	def delete(from:, where: nil)
		execute 'DELETE FROM %s%s;' % [
			identifier(from),
			clause('WHERE', where)
		]

		nil
	end

end; end
