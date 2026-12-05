# encoding: ASCII-8BIT
require_relative '../aux/string'
using StringAux

module Database; end

axial_transformations = {

	remove: -> (axes, obliviands) do
		axes -= obliviands
		{ axes:, new_sql_fragments: obliviands.map{ 'DROP COLUMN %s' % it.to_sql } }
	end,

	transform: -> (axes, transformations) do
		{ axes: axes | transformations, new_sql_fragments: nil }
	end,

	# Note: In many cases it is not necessary to lift all of the names. I don't have time at the moment to devise a
	# renaming algorithm that employs this fact.
	rename: -> (axes, changes) do
		old_names = axes.names
		axes ^= changes

		lifted_names = {}
		new_sql_fragments = old_names.map do |old|
			lifted_names[old] = '^%s' % old.db_string
			'RENAME COLUMN %s TO "%s"' % [ old.to_sql, lifted_names[old] ]
		end

		lifted_names.each do |old, lifted|
			new_sql_fragments << 'RENAME COLUMN "%s" TO %s' % [
				lifted, (changes.include?(old) ? changes[old] : old).to_sql ]
		end

		{ axes:, new_sql_fragments: }
	end,

	add: -> (axes, additions) do
		axes += additions
		{ axes:, new_sql_fragments: additions.names.map{ 'ADD COLUMN %s TEXT' % it.to_sql } }
	end,

	permute: -> (axes, permutation) do
		{axes: axes * permutation, new_sql_fragments: nil}
	end

}

Database.define_singleton_method :transform_axes do
		|space_name, remove: nil, transform: nil, rename: nil, add: nil, permute: nil|

	axes = axis_list_for space_name
	original_hash = axes.hash

	sql_fragments = []
	axial_transformations.each do |name, function|
		next if args[name].nil?
		function[axes, args[name]] => { axes:, new_sql_fragments: }
		new_sql_fragments&.then { sql_fragments.concat(it) }
	end

	if axes.hash != original_hash
		execute 'UPDATE %s SET "axes" = %s WHERE "name" IS %s;',
			SchemaName.to_sql, axes.db_string.to_sql, space_name.to_sql
	end

	return if sql_fragments.empty?
	sql_fragments
		.map{ 'ALTER TABLE %s %s;' % [space_name.to_sql, it] }
		.join("\n")
		.then { immediate_transaction { execute it } }

	nil
end

Database.define_singleton_method :rename_space do |old, new|
	raise TypeError if not old.instance_of? Alpha
	raise TypeError if not new.instance_of? Alpha
	immediate_transaction do
		execute 'ALTER TABLE %s RENAME TO %s;', old.to_sql, new.to_sql
		execute 'UPDATE %s SET "name" = %s WHERE "name" IS %s;',
			SchemaName.to_sql, new.db_string.to_sql, old.db_string.to_sql
	end
	nil
end
