Right now, the way I am handling the reordering of columns is to just change the order in the schema. The idea is that when a row is requested by the server, I would do one of two things: 1) yield the row to the server as-is, but with some additional information that allows the row's proper order to be determined, or 2) reorder the values to match the schema _before_ yielding the row to the server. I have a better idea that I may be able to implement eventually. I don't know if there is a term for this kind of design pattern, but the basic idea is that, when the user reorders the columns, I would start a background task that does something like this:
* Create a new table with the columns in the new order.
* For each row in the old table:
	* Read the row out of the database.
	* Reorder the values in the row to match the new column order.
	* Insert the reordered version of the row into the new table.
	* Delete the old row from the old table.
* If a row needs to be read (e.g., because the user is trying to load a page):
	* If the row has been reordered, provide the reordered version of the row.
	* If not, either prioritize that row in the reordering process or provide the additional data needed for the server to determine its proper order.
* When all of the rows have been reordered, drop the old table, and then rename the new table to have the old table's name.

The main "read-reorder-insert-delete" loop could operate on the table in chunks in order to reduce the number of disk accesses. It would be important to prevent race conditions of course, and to make sure that, when the loop gets interrupted, nothing gets mixed up, and the loop can go back to what it was doing without any problems.

Re: `columnar_schema_for` method:

```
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
```

Or:
		
```
	determine_type = if default_type.instance_of?(Proc)
		-> { it.has_key?(:type) ? it[:type] : default_type.call(it[:name]) }
	else
		-> { it.has_key?(:type) ? it[:type] : default_type }
	end
	columns.map { '%s:%s' % [ it[:name], determine_type[it] ] }.join(' ')
```


 Or:

```
	determine_default_type = if default_type.instance_of?(Proc)
		-> { default_type.call(it[:name]) }
	else
		->(x) { default_type }
	end
	columns.map do
		'%s:%s' % [
			it[:name],
			it.has_key?(:type) ? it[:type] : determine_default_type[it]
		]
	end.join(' ')
```

 Or:

```
	if default_type.instance_of? Proc
		columns.map do
			'%s:%s' % [
				it[:name],
				it.has_key?(:type) ? it[:type] : default_type[it]
			]
		end.join(' ')
	else
		columns.map do
			'%s:%s' % [
				it[:name],
				it.has_key?(:type) ? it[:type] : default_type
			]
		end.join(' ')
	end
```

I could use Hash's default-value/default-proc functionality, but doing that non-destructively might still
incur runtime overhead, and this method doesn't own the `columns` argument.

\*sigh\*
