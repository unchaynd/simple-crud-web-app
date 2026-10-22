$.trim = (string) -> string.trim()

$(document).ready ->
	$('.sortable').sortable( {
		placeholder: 'placeholder',
		forcePlaceholderSize: true,
		axis: 'x',
		containment: 'parent',
	} )
