Note: I know that SQLite3 supports statements with variables/parameters (see page linked below), and one idea for
future development of this project would be to make it use that functionality. For right now though, I'm just
generating the statements completely on the Ruby side.

https://www.sqlite.org/lang_expr.html#parameters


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

