extends Node



func _on_goto_1_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/game.tscn")


func _on_goto_2_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/game_2.tscn")


func _on_sfx_slider_value_changed(value: float) -> void:
	print(value)
	

func _on_vol_slider_value_changed(value: float) -> void:
	print(value)
