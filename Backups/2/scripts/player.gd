extends CharacterBody2D

const RUTER := 16

var goal_reached
var nogo = false
var plow = false
func _process(_delta: float) -> void:
	
	var move_dir := Vector2.ZERO

	if nogo == false:
		if Input.is_action_pressed("up"):
			move_dir = Vector2(0, -1)
			$walk.start()
			nogo = true
		elif Input.is_action_pressed("down"):
			move_dir = Vector2(0, 1)
			$walk.start()
			nogo = true
		elif Input.is_action_pressed("left"):
			move_dir = Vector2(-1, 0)
			$walk.start()
			nogo = true
		elif Input.is_action_pressed("right"):
			move_dir = Vector2(1, 0)
			$walk.start()
			nogo = true
			
		if move_dir != Vector2.ZERO:
			try_move_grid(move_dir)

func try_move_grid(dir: Vector2) -> void:
	var move_vector = dir * RUTER
	if not test_move(global_transform, move_vector):
		position += move_vector  # Ingen hindringer

func _on_walk_timeout() -> void:
	nogo = false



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

func reset():
	$AnimatedSprite2D.play("default")
	plow = false

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.has_method("fire"):
		get_tree().reload_current_scene()
		
	if area.has_method("plow"):
		print("PLOW")
		area.queue_free()
		$AnimatedSprite2D.play("plow")
		plow = true
