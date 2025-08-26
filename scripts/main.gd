extends Node2D

@onready var one_node = $one
@onready var tilemap = one_node.get_node("Layer0")
@onready var player: CharacterBody2D = $player
var lava_scene = preload("res://scenes/fire.tscn")

const TILE_ID_LAVA = 2
const TILE_ID_VOID = -1
const TILE_ID_ICE = 1

@export var spread_delay: float = 0.7

var lava_spread_queue: Array = []
var visited_cells: Dictionary = {}
var neighbor_tracker: Dictionary = {}
var spread_timer: Timer
var levels_completed = 0

func _ready():
	spread_timer = Timer.new()
	spread_timer.wait_time = spread_delay
	spread_timer.one_shot = false
	add_child(spread_timer)
	spread_timer.connect("timeout", Callable(self, "_on_spread_timer_timeout"))
	setup_lava_spread()
	spread_timer.start()  # 🔥 Starter alltid, uansett om lava-køen er tom

	# Startnivå
	if not one_node:
		one_node = $one
	tilemap = one_node.get_node("Layer0")

func _process(_delta):
	if player.goal_reached:
		player.goal_reached = false
		levels_completed += 1
		await remove_old_level()
		await load_next_level()

func setup_lava_spread():
	if not tilemap:
		print("TileMap not found!")
		return

	find_initial_lava()

	if lava_spread_queue.size() > 0:
		spread_timer.start()
	else:
		refresh_neighbors()

func find_initial_lava():
	lava_spread_queue.clear()
	visited_cells.clear()
	neighbor_tracker.clear()

	var map_size = tilemap.get_used_rect().size
	for y in range(map_size.y):
		for x in range(map_size.x):
			var pos = Vector2i(x, y)
			if tilemap.get_cell_source_id(0, pos) == TILE_ID_LAVA:
				lava_spread_queue.append(pos)
				visited_cells[pos] = true
				add_neighbors_to_tracker(pos)

func _on_spread_timer_timeout():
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

		if visited_cells.has(neighbor):
			continue

		var tile_id = tilemap.get_cell_source_id(0, neighbor)
		if tile_id == TILE_ID_VOID:
			tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
			visited_cells[neighbor] = true
			add_neighbors_to_tracker(neighbor)
			add_lava_instance_at(neighbor)
			lava_spread_queue.append(neighbor)

func add_neighbors_to_tracker(cell: Vector2i):
	for dir in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var neighbor = cell + dir
		neighbor_tracker[neighbor] = true

func refresh_neighbors():
	neighbor_tracker.clear()
	for cell in visited_cells.keys():
		add_neighbors_to_tracker(cell)

func check_void_neighbors():
	for neighbor in neighbor_tracker.keys():
		if not tilemap.get_used_rect().has_point(neighbor):
			continue
		if visited_cells.has(neighbor):
			continue
		if tilemap.get_cell_source_id(0, neighbor) == TILE_ID_VOID:
			tilemap.set_cell(0, neighbor, TILE_ID_LAVA)
			visited_cells[neighbor] = true
			add_neighbors_to_tracker(neighbor)
			add_lava_instance_at(neighbor)
			lava_spread_queue.append(neighbor)

	# Vi vil sjekke disse på nytt senere
	# Ikke tøm neighbor_tracker

func add_lava_instance_at(cell: Vector2i):
	var lava_instance = lava_scene.instantiate()
	lava_instance.position = tilemap.map_to_local(cell)
	if one_node and one_node.is_inside_tree():
		one_node.add_child(lava_instance)
	else:
		add_child(lava_instance)

func remove_old_level():
	if has_node("one"):
		var old = $one
		old.name = "TO_DELETE"
		old.queue_free()
		await get_tree().process_frame
		while has_node("TO_DELETE"):
			await get_tree().process_frame

	# Fjern gamle lava-noder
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
		one_node = $one
		tilemap = one_node.get_node("Layer0")
		reset_player_position()
		setup_lava_spread()

func reset_player_position():
	player.position = Vector2(24, 136)
	player.reset()

func wait_for_node(node_path: String) -> void:
	while not has_node(node_path):
		await get_tree().process_frame
