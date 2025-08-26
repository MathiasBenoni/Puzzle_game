extends Area2D



func _on_body_entered(body: Node2D) -> void:
	body.goal_reached = true
