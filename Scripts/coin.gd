extends Node2D
@onready var score: Label = $"../../Canvas_score/Score"
@onready var pickup: AudioStreamPlayer = %Pickup


func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(self, "position:y", position.y - 12, 0.15)
	tween.tween_property(self, "position:y", position.y, 0.15)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Global.coins += 1
		Global.points += 100
		pickup.play()
		print(Global.coins)
		print(Global.points)
		queue_free()
