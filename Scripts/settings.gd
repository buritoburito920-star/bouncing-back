extends Button

@onready var panel: Panel = $"../Panel"




func _on_pressed() -> void:
	if panel.visible:
		panel.visible = false
	else:
		panel.visible = true
