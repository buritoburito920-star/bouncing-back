extends Button

#main



func _on_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/game.tscn")
	Global.collected_coin = []
	Global.health = 3
	Global.points = 0
	Global.coins = 0
