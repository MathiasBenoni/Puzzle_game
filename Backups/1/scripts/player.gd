extends CharacterBody2D

const RUTER := 16

var goal_reached


func _process(_delta: float) -> void:
	
	var move_dir := Vector2.ZERO

	if Input.is_action_just_pressed("up"):
		move_dir = Vector2(0, -1)
	elif Input.is_action_just_pressed("down"):
		move_dir = Vector2(0, 1)
	elif Input.is_action_just_pressed("left"):
		move_dir = Vector2(-1, 0)
	elif Input.is_action_just_pressed("right"):
		move_dir = Vector2(1, 0)

	if move_dir != Vector2.ZERO:
		try_move_grid(move_dir)
		
		
	
	if goal_reached:
		print("JA")
		goal_reached = false

func try_move_grid(dir: Vector2) -> void:
	var move_vector = dir * RUTER
	if not test_move(global_transform, move_vector):
		position += move_vector  # Ingen hindringer



# GAMMEL KODE
#######################################################
#extends CharacterBody2D
#
#const RUTER = 16
#
#var nogo = false
#var goal_reached := false
#
#func _ready() -> void:
	#position = Vector2(24, 136)
#
#func _process(_delta: float) -> void:
	#
	#
	#if goal_reached:
		#print("OK")
		#goal_reached = false
#
		#
	#if Input.is_action_just_pressed("up"):
		#position.y -= RUTER
	#if Input.is_action_just_pressed("down"):
		#position.y += RUTER
#
	#if Input.is_action_just_pressed("left"):
		#position.x -= RUTER
	#if Input.is_action_just_pressed("right"):
		#position.x += RUTER
