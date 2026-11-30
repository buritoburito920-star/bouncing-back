extends Button
@onready var panel: Panel = $"../.."



func _on_pressed() -> void:
	panel.visible = false
