# encoding: ASCII-8BIT
require_relative '../topology/prime'

require_relative '../aux/bool'
require_relative '../aux/proc'
using ProcAux


PrimeType.construct(
	name: 'Bool',
	binds_to: Bool,
	sql_literal_type: IntegerLiteral,

	decode: -> { it.zero? : 0 : 1 },

	transcode_to: {
		Bool: :itself,
		Int: :to_i,
		Real: :to_f,
		String: :to_s
	},

	convert_to: {
		Int: :to_i,
		Real: :to_f,
		String: :to_s
	}
)

PrimeType.construct(
	name: 'Date',
	binds_to: Date,
	sql_literal_type: IntegerLiteral,

	decode: -> { Date.new(it[9..31] - 4000, it[5..8] + 1, it[0..4] + 1) }
	to_literal: -> { (it.year << 9) & ((it.month - 1) << 5) & (it.day - 1) }

	transcode_to: {
		Bool: -> { it[9..31] < 4000 ? 0 : 1 },
		Date: :itself,
		Int: :itself,
		Real: :to_f,
		String: -> { Date.new(it[9..31] - 4000, it[5..8] + 1, it[0..4] + 1).strftime('%Y-%m-%d') }
	},

	convert_to: {
		Bool: -> { it < Date.new ? 0 : 1 },
		Int: -> { (it.year << 9) & ((it.month - 1) << 5) & (it.day - 1) },
		Real: -> { ((it.year << 9) & ((it.month - 1) << 5) & (it.day - 1)).to_f },
		String: -> { it.strftime '%Y-%m-%d' }
	}
)

PrimeType.construct(
	name: 'Int',
	binds_to: Integer,
	sql_literal_type: IntegerLiteral,

	transcode_to: {
		Bool: -> { it.zero? 0 : 1 },
		Int: :itself,
		Real: :to_f,
		String: :to_s
	}

	convert_to: {
		Bool: -> { Bool[it.nonzero?] },
		Real: :to_f,
		String: :to_s,
	}
)


PrimeType.construct(
	name: 'Real',
	sql_literal_type: FloatLiteral,
	binds_to: Float,

	transcode: {
		Bool: -> { Bool[not it.negative?] },
		Int: :to_i,
		Real: :itself,
		String: :to_s
	},

	convert_to: {
		Bool: -> { it.negative? ? 0 : 1 },
		Int: :to_i,
		String: :to_s,
	}
)

PrimeType.construct(
	name: 'String',
	sql_literal_type: StringLiteral,
	binds_to: String,

	transcode: {
		Bool: -> { Bool[not it.empty?] },
		Int: :to_i,
		Real: :to_f
	}
)

