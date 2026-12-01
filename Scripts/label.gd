extends Label
@onready var button: Button = $"../../Button"
@onready var label: Label = $"."
@onready var label_2: Label = $"../Label2"
@onready var label_3: Label = $"../Label3"
@onready var label_4: Label = $"../Label4"
@onready var label_5: Label = $"../Label5"
@onready var label_6: Label = $"../Label6"
@onready var label_4_2: Label = $"../Label4_2"

func _ready() -> void:
	fade_in(label)
	await get_tree().create_timer(2).timeout
	fade_out(label)
	await get_tree().create_timer(1).timeout
	fade_in(label_2)
	await get_tree().create_timer(3).timeout
	fade_out(label_2)
	await get_tree().create_timer(1).timeout
	fade_in(label_3)
	await get_tree().create_timer(3).timeout
	fade_out(label_3)
	await get_tree().create_timer(1).timeout
	fade_in(label_4)
	await get_tree().create_timer(3).timeout
	fade_out(label_4)
	await get_tree().create_timer(1).timeout
	fade_in(label_4_2)
	await get_tree().create_timer(3).timeout
	fade_out(label_4_2)
	await get_tree().create_timer(1).timeout
	fade_in(label_5)
	await get_tree().create_timer(3).timeout
	fade_out(label_5)
	await get_tree().create_timer(1).timeout
	fade_in(button)
	fade_in(label_6)

func fade_in(t):
	t.visible = true
	t.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(t, "modulate:a", 1.0, 1.0)
	if t == label_6:
		label_6.text = "Points: " + str(Global.points)
func fade_out(t):
	t.visible = true
	var tween = create_tween()
	tween.tween_property(t, "modulate:a", 0.0 , 1.0)
