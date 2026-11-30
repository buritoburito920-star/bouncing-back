extends Node
@onready var sfx_slider: HSlider = $"../SFX_Slider"
@onready var vol_slider: HSlider = $"../Vol_Slider"

func _ready() -> void:
	vol_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")))
	sfx_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")))

func _on_goto_1_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/game.tscn")
	Global.collected_coin = []
	Global.health = 3
	Global.points = 0
	Global.coins = 0


func _on_goto_2_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/game_2.tscn")
	Global.collected_coin = []
	Global.health = 3
	Global.points = 0
	Global.coins = 0

func _on_sfx_slider_value_changed(value: float) -> void:
	var bus = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	AudioServer.set_bus_mute(bus, value <= 0.01)


func _on_vol_slider_value_changed(value: float) -> void:
	var bus = AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	AudioServer.set_bus_mute(bus, value <= 0.01)
