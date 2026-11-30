extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var enemy: CollisionShape2D = $AnimatedSprite2D/Enemy_ptp/Enemy
@onready var modulate_timer: Timer = $Modulate_timer
@onready var right_ledge_cast: RayCast2D = $AnimatedSprite2D/RightLedgeCast
@onready var right_wall_cast: RayCast2D = $AnimatedSprite2D/RightWallCast
@onready var left_wall_cast: RayCast2D = $AnimatedSprite2D/LeftWallCast
@onready var left_ledge_cast: RayCast2D = $AnimatedSprite2D/LeftLedgeCast

@export var coin_kill = false
@export var heart_kill = false

var direction = 1
var health := 3
var last_position := 0
var knockback_dir = 0
var knockback_velocity := 0.0

const SPEED := 60
const POSITION_LIMIT_R := 50
const POSITION_LIMIT_L := -50
const KNOCKBACK_STRENGTH := 150.0
const coin_scene = preload("res://Scenes/coin.tscn")
const heart_scene = preload("res://Scenes/heart.tscn")

func _process(delta: float) -> void:
	knockback_dir = Global.attack_knockback_direction
	if abs(knockback_velocity) > 0.1:
		animated_sprite_2d.position.x += knockback_velocity * delta
		knockback_velocity = move_toward(knockback_velocity, 0.0, 600.0 * delta)
	else:
		animated_sprite_2d.position.x += SPEED * direction * delta
		animated_sprite_2d.play("Walk")
		if animated_sprite_2d.position.x >= POSITION_LIMIT_R:
			animated_sprite_2d.flip_h = true
			direction = -1
		elif animated_sprite_2d.position.x <= POSITION_LIMIT_L:
			animated_sprite_2d.flip_h = false
			direction = 1
		elif right_wall_cast.is_colliding() and direction > 0:
			animated_sprite_2d.flip_h = true
			direction = -direction
		elif left_wall_cast.is_colliding() and direction < 0:
			animated_sprite_2d.flip_h = false
			direction = -direction
		elif not right_ledge_cast.is_colliding() and direction > 0:
			animated_sprite_2d.flip_h = true
			direction = -direction
		elif not left_ledge_cast.is_colliding() and direction < 0:
			animated_sprite_2d.flip_h = false
			direction = -direction

func _on_enemy_ptp_body_entered(body: Node2D) -> void:
	last_position = animated_sprite_2d.position.y
	if body.name == "Attack2":
		health -= 1
		animated_sprite_2d.modulate = Color.RED
		modulate_timer.start()
		print(knockback_dir)
		var push_dir = Global.attack_knockback_direction
		if push_dir == 0:
			push_dir = direction
		knockback_velocity = push_dir * KNOCKBACK_STRENGTH
		if health <= 0:
			queue_free()
			if coin_kill:
				var coin = coin_scene.instantiate()
				coin.global_position = animated_sprite_2d.global_position
				get_tree().current_scene.add_child(coin)
			elif heart_kill:
				var heart = heart_scene.instantiate()
				heart.global_position = animated_sprite_2d.global_position
				get_tree().current_scene.add_child(heart)


func _on_modulate_timer_timeout() -> void:
	animated_sprite_2d.modulate = Color.WHITE


func _on_test_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		Global.health -= 1
		print(Global.health)
		if Global.health <= 0:
			get_tree().change_scene_to_file("res://Scenes/death_screen.tscn")
