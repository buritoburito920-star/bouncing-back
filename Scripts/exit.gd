extends Area2D
@onready var player: CharacterBody2D = $"../Player"



func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		get_tree().change_scene_to_file("res://Scenes/end_screen.tscn")
