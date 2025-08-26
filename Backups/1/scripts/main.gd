extends Node2D

@onready var tilemap = $one/Layer0  # Referer til TileMap (Layer0)
var lava_scene = preload("res://scenes/fire.tscn")  # Path til fire.tscn

const TILE_ID_FLOOR = 4
const TILE_ID_LAVA = 2
const TILE_ID_VOID = -1
const TILE_ID_ICE = 1

@export var spread_delay: float = 0.6  # Hvor raskt lavaen sprer seg (i sekunder)

var lava_spread_queue = []    # Kø for lava-spredning
var visited_cells = {}        # For å unngå å besøke celler flere ganger
var neighbor_tracker := {}    # For å spore nabolag til lava

@onready var spread_timer: Timer = Timer.new()

func _ready():
	if not tilemap:
		print("TileMap not found!")
		return
	
	print("TileMap found: ", tilemap)

	# Finn alle lava-tiles ved start
	var map_size = tilemap.get_used_rect().size
	for y in range(map_size.y):
		for x in range(map_size.x):
			var pos = Vector2i(x, y)
			if tilemap.get_cell_source_id(0, pos) == TILE_ID_LAVA:
				lava_spread_queue.append(pos)
				visited_cells[pos] = true
				add_neighbors_to_tracker(pos)

	# Start spredningen med en timer
	spread_timer.wait_time = spread_delay
	spread_timer.one_shot = false
	spread_timer.autostart = true
	add_child(spread_timer)
	spread_timer.connect("timeout", Callable(self, "on_spread_timer_timeout"))

# Timer som kjører spredning
func on_spread_timer_timeout():
	if lava_spread_queue.size() > 0:
		# Vi lager en kopi av køen og tømmer hovedkøen for å unngå konflikter
		var current_batch = lava_spread_queue.duplicate()
		lava_spread_queue.clear()

		for cell in current_batch:
			spread_lava(cell)

	check_void_neighbors()

# Spre lava fra et spesifisert punkt
func spread_lava(current_cell: Vector2i):
	if not tilemap.get_used_rect().has_point(current_cell):
		return

	var directions = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	
	for dir in directions:
		var neighbor = current_cell + dir
		
		if not tilemap.get_used_rect().has_point(neighbor):
			continue
		
		var tile_id = tilemap.get_cell_source_id(0, neighbor)

		if (tile_id == TILE_ID_FLOOR or tile_id == TILE_ID_VOID) and not visited_cells.has(neighbor):
			print("Setter lava på: ", neighbor)
			tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
			lava_spread_queue.append(neighbor)
			visited_cells[neighbor] = true

			# Instansier lavaen visuelt
			var lava_instance = lava_scene.instantiate()
			var world_pos = tilemap.map_to_local(neighbor)
			lava_instance.position = world_pos
			add_child(lava_instance)

			# Oppdater nabolaget
			add_neighbors_to_tracker(neighbor)

# Legger til naboene i trackeren vår
func add_neighbors_to_tracker(cell: Vector2i):
	var directions = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	for dir in directions:
		var neighbor = cell + dir
		if neighbor not in neighbor_tracker:
			neighbor_tracker[neighbor] = true

# Kontinuerlig sjekk på void-naboer rundt lava
func check_void_neighbors():
	if neighbor_tracker.size() == 0:
		return  # Ingen nabolag å sjekke

	# Lag en kopi av alle nøkler for å unngå modifikasjonsfeil
	var keys = neighbor_tracker.keys()

	for neighbor in keys:
		if not tilemap.get_used_rect().has_point(neighbor):
			continue
		
		var tile_id = tilemap.get_cell_source_id(0, neighbor)
		if tile_id == TILE_ID_VOID:
			print("Lava sprer seg til void: ", neighbor)
			tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
			lava_spread_queue.append(neighbor)
			visited_cells[neighbor] = true

			# Instansier lavaen visuelt
			var lava_instance = lava_scene.instantiate()
			var world_pos = tilemap.map_to_local(neighbor)
			lava_instance.position = world_pos
			add_child(lava_instance)

			# Fjern den fra trackeren for å unngå dobbel sjekk
			neighbor_tracker.erase(neighbor)


func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("reload"):
		get_tree().reload_current_scene()
