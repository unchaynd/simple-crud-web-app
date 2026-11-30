create_table

	Description: creates a new table

	Syntax:

		create_table(

			table_name : Symbol,

			columns : non-empty Array of Hash[
				name: Symbol,
				(type: Symbol[ member of Database::Types.keys ])
			]

		) -> nil

	Semantics:

	-	table_name: the name for the new table

	-	columns: specifications for each column of the new table
		-	name: the new column's name,
		-	type: the new column's type; Database::DefaultType is used when this entry is absent

	Remarks:
		the `type` parameter does NOT specify the type affinity for the underlying SQLite3 database column; it merely
		specifies the type that the column is to be regarded as having by everything on the server side of the database
		proxy


update_table

	Description: makes schematic changes to a table

	Syntax:

		update_table(

			table_name : Symbol,

			diff : Hash[
				(rename_table: Symbol),
				(columns: Array[
					directive : Symbol[ create, keep ],
					name : Symbol,
					(arguments : Hash of Symbol to Symbol)
				])
			]

		) -> nil

	Semantics:

	-	table_name: the name of the operand table

	-	diff: a representation of the changes that are to be made
		-	rename_table: the new name for the table
		-	columns: specifications for each column that is to be in the modified table
			-	directive:
				-	create: indicates that this specification represents a column that is to be created
				-	keep: indicates that this specification represents an existing column
			-	name: for an existing column, its current name; for a new column, its initial name
			-	arguments: for an existing column, the changes that are to be made to it (if any); for a new column,
				the specification for it (besides its name); currently the only meaningful entries are:
					for existing columns:
					-	name: Symbol -- the new name for the column
					-	type: Symbol[ member of Database::Types.keys ] -- the new type for the column
					for new columns:
					-	type: Symbol -- the new column's type; Database::DefaultType is used when either this entry or
						the `arguments` argument itself is absent
				all other entries have no effect on the table

	Remarks:
	-	any column not referred to in the `columns` parameter is deleted
	-	permutation of the columns is specified implicitly through the order of the specifications in the `columns`
		argument
	-	a column can be left unchanged, but still kept in the table, by putting a specification of the form
			[ :keep, <name of the existing column> ]
		or the form
			[ :keep, <name of the existing column>, <Hash with no meaningful entries> ]
		in the `columns` argument


infer_update_operations

	Description: used by `update_table` to infer from the `diff` argument exactly which database operations need to be
		done in order to effect the mutation that the diff specifies; returns a Hash that explicitly represents the
		operations

	Syntax:

		infer_update_operations(

			(the parameters have the same syntax as in `update_table`)

		) -> Hash[
			(delete: Array of Symbol),
			(change: Hash of Symbol to <Hash of Symbol to Symbol>),
			(add: Hash of Symbol to <Hash of Symbol to Symbol>),
			(set_table_schema: String),
			(rename_table: Symbol)
		]

	Semantics:

	-	(the parameters have the same semantics as in `update_table`)

	-	->:
		-	delete: the names of the columns that are to be deleted
		-	change: in each entry, the key names an existing column, and the value specifies what changes, if any, are
			to be made to that column; the semantics are the same as for the `spec`
		-	add: in each entry, the key names a column that is to be created, and the value is the specifications for
			the new column (besides its name)
		-	set_table_schema: the table's new schema specification
		-	rename_table: the new name for the table

		the values of the `change` and `add` values have the same semantics as the `spec` parameter in `update_table`
