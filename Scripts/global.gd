extends Node

var use_custom_spawn: bool = false
var spawn_position: Vector2 = Vector2.ZERO
var collected_coin: Array[String] = []
var coins = 0
var health := 3
var points := 0
var attack_knockback_direction = 0
var game_2 = false
var boss_health = 20
var boss_attackable = false
