extends Node2D
@onready var pickup: AudioStreamPlayer = %Pickup



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Global.health += 1
		pickup.play()
		var heal = clamp(Global.health, 1, 3)
		Global.health = heal
		queue_free()
