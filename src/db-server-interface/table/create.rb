module Database
class << self

	def create_table table_name, columns

		Proxy.create_table table_name, columns.map{ it.slice[:name] }

		Proxy.insert_into Schema, {
			name: table_name,
			columns: to_columnar_schema(columns)
		}

		nil
	end

	def to_columnar_schema(columns, default_type: DefaultType)
		# TODO: Argghhh... It seems that there is a tradeoff here (in Ruby at least) between repeating code in the
		# source file and repeating work at runtime. I know that computers are so fast that repeating the work at
		# runtime probably wouldn't ever matter, but structuring the logic that way still bothers me deeply. See note
		# in notes.md.
		columns.map do
			'%s:%s' % [
				it[:name],

				case
				when it.has_key?(:type) then it[:type]
				when default_type.instance_of?(Proc) then default_type.call(it[:name])
				else default_type
				end
			]
		end.join(' ')

	end

end; end
