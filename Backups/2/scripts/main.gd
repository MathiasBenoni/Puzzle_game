extends Node2D

@onready var tilemap = $one/Layer0
var lava_scene = preload("res://scenes/fire.tscn")

const TILE_ID_FLOOR = 4
const TILE_ID_LAVA = 2
const TILE_ID_VOID = -1
const TILE_ID_ICE = 1

@export var spread_delay: float = 0.6
@onready var player: CharacterBody2D = $player

var levels_completed = 0
var lava_spread_queue = []
var visited_cells = {}
var neighbor_tracker := {}

@onready var spread_timer: Timer = Timer.new()

func _ready():
	setup_lava_spread()

func setup_lava_spread():
	if not tilemap:
		print("TileMap not found!")
		return

	find_initial_lava()

	spread_timer.wait_time = spread_delay
	spread_timer.one_shot = false
	spread_timer.autostart = true
	add_child(spread_timer)
	spread_timer.connect("timeout", Callable(self, "on_spread_timer_timeout"))

func find_initial_lava():
	lava_spread_queue.clear()
	visited_cells.clear()
	neighbor_tracker.clear()

	var found_lava = false
	var map_size = tilemap.get_used_rect().size
	for y in range(map_size.y):
		for x in range(map_size.x):
			var pos = Vector2i(x, y)
			if tilemap.get_cell_source_id(0, pos) == TILE_ID_LAVA:
				lava_spread_queue.append(pos)
				visited_cells[pos] = true
				add_neighbors_to_tracker(pos)
				found_lava = true

	if not found_lava:
		spread_timer.stop()
	else:
		spread_timer.start()

func on_spread_timer_timeout():
	if lava_spread_queue.size() > 0:
		var current_batch = lava_spread_queue.duplicate()
		lava_spread_queue.clear()
		for cell in current_batch:
			spread_lava(cell)

	check_void_neighbors()

func spread_lava(current_cell: Vector2i):
	if not tilemap or not tilemap.get_used_rect().has_point(current_cell):
		return

	for dir in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var neighbor = current_cell + dir
		if not tilemap.get_used_rect().has_point(neighbor):
			continue

		var tile_id = tilemap.get_cell_source_id(0, neighbor)
		if (tile_id == TILE_ID_FLOOR or tile_id == TILE_ID_VOID) and not visited_cells.has(neighbor):
			tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
			lava_spread_queue.append(neighbor)
			visited_cells[neighbor] = true

			var lava_instance = lava_scene.instantiate()
			lava_instance.position = tilemap.map_to_local(neighbor)
			if has_node("one"):
				$one.add_child(lava_instance)
			else:
				add_child(lava_instance)

			add_neighbors_to_tracker(neighbor)

func add_neighbors_to_tracker(cell: Vector2i):
	for dir in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var neighbor = cell + dir
		if neighbor not in neighbor_tracker:
			neighbor_tracker[neighbor] = true

func check_void_neighbors():
	if neighbor_tracker.size() == 0 or not tilemap:
		return

	for neighbor in neighbor_tracker.keys():
		if not tilemap.get_used_rect().has_point(neighbor):
			continue

		var tile_id = tilemap.get_cell_source_id(0, neighbor)
		if tile_id == TILE_ID_VOID:
			tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
			lava_spread_queue.append(neighbor)
			visited_cells[neighbor] = true

			var lava_instance = lava_scene.instantiate()
			lava_instance.position = tilemap.map_to_local(neighbor)
			add_child(lava_instance)

			neighbor_tracker.erase(neighbor)

func _process(_delta: float) -> void:
	if player.goal_reached:
		player.goal_reached = false
		levels_completed += 1

		await remove_old_level()
		await load_next_level()

func remove_old_level():
	if has_node("one"):
		var old = $one
		old.name = "TO_DELETE"
		old.queue_free()
		await get_tree().process_frame
		while has_node("TO_DELETE"):
			await get_tree().process_frame

	# Fjern gamle lava-noder også
	for child in get_children():
		if child.scene_file_path == "res://scenes/fire.tscn":
			child.queue_free()
			

func load_next_level():
	
	var path = "res://scenes/levels/%d.tscn" % levels_completed
	var scene = load(path)
	if scene and scene is PackedScene:
		var instance = scene.instantiate()
		instance.name = "one"
		add_child(instance)

		await wait_for_node("one/Layer0")
		tilemap = $one.get_node("Layer0")
		reset_player_position()
		setup_lava_spread()

func reset_player_position():
	player.position = Vector2(24, 136)
	player.reset()

func wait_for_node(node_path: String) -> void:
	while not has_node(node_path):
		await get_tree().process_frame
