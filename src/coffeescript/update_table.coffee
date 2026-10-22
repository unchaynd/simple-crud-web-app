$ ->
	$('.permute-left').on 'click', ->
		operand = $(this).parent()
		prev = operand.prev()
		return if prev.length is 0
		operand.detach().insertBefore(prev)

	$('.permute-right').on 'click', ->
		operand = $(this).parent()
		next = operand.next()
		return if next.length is 0
		operand.detach().insertAfter(next)

	$('#new-col').on 'click', ->
		$('#new-colspec').clone().removeAttr('id hidden inert').appendTo('#colspecs')

	$('#update-table-form').on 'submit', (event) ->
		tableNameInput = $('#table-name')
		tableNameInput.attr('name', 'table_name') if tableNameInput.val() != tableNameInput.attr('value')
		ord = 0
		$('.colspec').each ->
			colspec = $(this)
			if colspec.find('.remove').prop('checked')
				colspec.find('.spec > :input').removeAttr('name')
				return
			originalOrdInput = colspec.find('.original-ord')
			prefix = "col#{ord}"
			if originalOrdInput.length == 0
				colspec.find('.name').attr('name', "#{prefix}_name")
				colspec.find('.type').attr('name', "#{prefix}_type")
			else
				originalOrdInput.attr('name', "#{prefix}_original_ord")
				nameInput = colspec.find('.name')
				nameInput.attr('name', "#{prefix}_name") if nameInput.val() != nameInput.attr('value')
				# TODO: It should never happen during nominal operation, but it's completely possible for none of the
				# `option` elements to have the `selected` attribute here. This could happen if the end user tampers
				# with the HTML before submitting the form, but it could also occur if, when the HTML was generated
				# by the server, the Database::Types hash was out of sync with the database file, or the `columns`
				# value of this table's schema entry was corrupt. It might be a good idea to address this case
				# eventually, but in the meantime I'm making it so that a change in the column's type is only requested
				# if the currently selected option does *not* have the `selected` attribute.
				typeInput = colspec.find('.type')
				if typeof typeInput.children().filter(':selected').attr('selected') == "undefined"
					typeInput.attr('name', "#{prefix}_type")
			ord += 1
