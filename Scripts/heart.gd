extends Node2D



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Global.health += 1
		var heal = clamp(Global.health, 1, 3)
		Global.health = heal
		queue_free()
