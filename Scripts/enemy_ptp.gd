extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var enemy: CollisionShape2D = $AnimatedSprite2D/Enemy_ptp/Enemy
@onready var modulate_timer: Timer = $Modulate_timer

var direction = 1
var health := 3
var last_position := 0
var knockback_dir = 0


const SPEED := 60
const POSITION_LIMIT_R := 50
const POSITION_LIMIT_L := -50
const knockbackx := 20
const knockbacky := 20

func _process(delta: float) -> void:
	knockback_dir = Global.attack_knockback_direction
	animated_sprite_2d.position.x += SPEED * direction * delta
	animated_sprite_2d.play("Walk")
	if animated_sprite_2d.position.x >= POSITION_LIMIT_R:
		animated_sprite_2d.flip_h = true
		direction = -1
	if animated_sprite_2d.position.x <= POSITION_LIMIT_L:
		animated_sprite_2d.flip_h = false
		direction = 1


func _on_enemy_ptp_body_entered(body: Node2D) -> void:
	last_position = animated_sprite_2d.position.y
	if body.name == "Attack2":
		health -= 1
		animated_sprite_2d.modulate = Color.RED
		modulate_timer.start()

		if health <= 0:
			queue_free()


func _on_modulate_timer_timeout() -> void:
	animated_sprite_2d.modulate = Color.WHITE
	animated_sprite_2d.position.x += knockbackx * direction
	animated_sprite_2d.position.y += knockbacky
	animated_sprite_2d.position.y = last_position


func _on_test_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Global.health -= 1
		print(Global.health)
		if Global.health <= 0:
			get_tree().change_scene_to_file("res://Scenes/death_screen.tscn")
