extends Label
@onready var score: Label = $"."

var points = 0

func _process(delta: float) -> void:
	if points < Global.points:
		points = Global.points
		add_points()
		
		



func add_points():
	score.text = "Points: " + str(points)
