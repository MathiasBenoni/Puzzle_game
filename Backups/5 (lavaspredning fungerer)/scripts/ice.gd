extends Area2D


func _on_area_entered(_area: Area2D) -> void:
	print("Is-blokk fjernet på posisjon: ", global_position)
	
	# Få referanse til TileMap
	var tilemap = get_parent()
	if tilemap:
		var tile_pos = tilemap.local_to_map(global_position)
		print("Fjerner is-blokk på TileMap posisjon: ", tile_pos)
		
		# Oppdater TileMap til void (-1)
		tilemap.set_cell(0, tile_pos, -1)
	
	# Send signalet og fjern blokken
	queue_free()
