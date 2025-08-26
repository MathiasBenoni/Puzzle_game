extends Node

@onready var tilemap = $Layer0  # Forutsetter at dette skriptet ligger på "one"-noden

const TILE_ID_FLOOR = 4
const TILE_ID_LAVA = 2

var lava_spread_queue = []  # Kø for lava-spredning
var visited_cells = {}  # For å unngå å besøke celler flere ganger

func _ready():
	print(tilemap)
	spread_lava(Vector2i(0, 0))  # Start ved (0, 0)

func spread_lava(start_position: Vector2i):
	lava_spread_queue.append(start_position)
	
	while lava_spread_queue.size() > 0:
		var current_cell = lava_spread_queue.pop_front()
		if current_cell in visited_cells:
			continue

		visited_cells[current_cell] = true
		
		var directions = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
		
		for dir in directions:
			var neighbor = current_cell + dir
			var tile_id = tilemap.get_cell_source_id(0, neighbor)

			if tile_id == TILE_ID_FLOOR:
				tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
				lava_spread_queue.append(neighbor)
