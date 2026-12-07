# encoding: ASCII-8BIT
require_relative '../topology/prime'

PrimeType.new(
	name: 'Int',
	sql_literal_type: Literal::Integer,
	ruby_binding_class: Integer,
	encode: -> { Literal::Integer[it] },
	decode: -> { it },
	transcode: {
		Float: ->{ it.to_f }
	}
)

PrimeType.new(
	name: 'Float',
	sql_expression_type: :float,
	binds_to: Float,
	encode: -> { Literal::Float[it] },
	decode: -> { it },

	transcode: {
		Int: => ->{ it.to_i },
	}
)
