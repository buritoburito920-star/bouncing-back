extends Button

#death

func _on_pressed() -> void:
	if not Global.game_2:
		get_tree().change_scene_to_file("res://Scenes/game.tscn")
	else:
		get_tree().change_scene_to_file("res://Scenes/game_2.tscn")
	Global.collected_coin = []
	Global.health = 3
	Global.points = 0
	Global.coins = 0
