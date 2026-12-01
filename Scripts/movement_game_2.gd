extends Node
@onready var player: CharacterBody2D = $".."
@onready var buffer_timer_2: Timer = $"../buffer_Timer2"
@onready var float_timer: Timer = $"../float_timer"
@onready var collision_shape_2d: CollisionShape2D = %CollisionShape2D
@onready var ledgespace: RayCast2D = %ledgespace
@onready var ledge_climber: RayCast2D = %ledge_climber
@onready var double_jump_animation_timer: Timer = $"../double_jump_animation_timer"
@onready var animations: Timer = $"../animations"
@onready var wall_slide: RayCast2D = %Wall_slide
@onready var dash_cool: Timer = $"../Dash_cool"
@onready var camera: Camera2D = $"../Camera2D"
@onready var attack: AnimatedSprite2D = $"../Attack"
@onready var attack_timer: Timer = $"../Attack_timer"
@onready var test: CollisionShape2D = $"../Attack2/CollsionShape2D"
@onready var modulate_timer: Timer = $"../Modulate_timer"
@onready var knock_back_timer: Timer = $"../KnockBack_timer"
@onready var animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D
@onready var color_rect: ColorRect = $"../ColorRect"
@onready var score: Label = $"../../Canvas_score/Score"
@onready var color_rect_green: ColorRect = $"../ColorRect2"
@onready var fire: AudioStreamPlayer = $"../../SFX/Fire"
@onready var pickup: AudioStreamPlayer = $"../../SFX/Pickup"
@onready var hit: AudioStreamPlayer = $"../../SFX/Hit"
@onready var jump: AudioStreamPlayer = $"../../SFX/Jump"
@onready var dash: AudioStreamPlayer = $"../../SFX/Dash"
@onready var hearts: HBoxContainer = $"../../Hearts"



enum STATE {
	FALL,
	FLOOR,
	JUMP,
	DOUBLE_JUMP,
	FLOAT,
	LEDGE_CLIMB,
	LEDGE_JUMP,
	WALL_SLIDE,
	WALL_JUMP,
	WALL_CLIMB,
	DASH,
	TURNING,
	KNOCKBACK,
}
var active_state := STATE.FALL
@onready var hearts_a = hearts.get_children()
var can_double_jump := false
var facing_direction = 1
var saved_position := Vector2.ZERO
var can_dash := false
var dash_jump_buffer := false
var is_sprinting := false
var health := 3


const FALL_GRAVITY := 1100
const FALL_VELOCITY := 500
const WALK_VELOCITY := 120
const JUMP_VELOCITY := -500
const JUMP_DECCELERATION := 1500
const DOUBLE_JUMP_VELOCITY := -450
const FLOAT_GRAVITY := 200
const FLOAT_VELOCITY := 100
const LEDGE_JUMP_VELOCITY := -100
const WALL_SLIDE_GRAVITY := 300
const WALL_SLIDE_VELOCITY := 500
const WALL_JUMP_LENG := 30
const WALL_JUMP_VELOCITY := -500
const WALL_CLIMB_VELOCITY := -300
const WALL_CLIMB_LENG := 40
const DASH_LENG := 100
const DASH_VELOCITY := 600
const SPRINT_VELOCITY := 250
const SPRINT_ACCEL := 1200
const FLOAT_ACCEL := 700
const KNOCKBACK_VELOCITY_Y := -200
const KNOCKBACK_VELOCITY_X := 600
const FULL_HEART = 72
const EMPTY_HEART = 108


func _ready() -> void:
	color_rect.color = Color(1, 0, 0, 0.2)
	color_rect_green.color = Color(0, 1, 0, 0.2)
	switch_state(active_state)
	ledge_climber.add_exception(player)
	attack.visible = false
	

func _physics_process(delta: float) -> void:
	process_state(delta)
	player.move_and_slide()
	
func switch_state(to_state: STATE) -> void:
	var previous_state := active_state 
	active_state = to_state
	
	match active_state:
		STATE.FALL:
			if previous_state != STATE.DOUBLE_JUMP:
				animated_sprite_2d.play("Jump_air")
			if previous_state == STATE.FLOOR:
				buffer_timer_2.start()
			
		STATE.FLOOR:
			can_double_jump = true
			can_dash = true
		
		STATE.JUMP:
			jump.play()
			if previous_state != STATE.TURNING: 
				animated_sprite_2d.play("Jumping")
			player.velocity.y = JUMP_VELOCITY
			buffer_timer_2.stop()
		
		STATE.DOUBLE_JUMP:
			jump.play()
			animated_sprite_2d.play("Double_jump") 
			player.velocity.y = DOUBLE_JUMP_VELOCITY
			can_double_jump = false
			is_sprinting = false
			
		STATE.FLOAT:
			if float_timer.time_left > 0:
				active_state = previous_state
				return
			animated_sprite_2d.play("Float")
			player.velocity.y = 0
			is_sprinting = false
		
		STATE.LEDGE_CLIMB:
			pickup.play()
			animated_sprite_2d.play("LedgeClimb")
			player.velocity = Vector2.ZERO
			
			player.global_position.y = ledge_climber.get_collision_point().y
			can_double_jump = true
		
		STATE.LEDGE_JUMP:
			jump.play()
			animated_sprite_2d.play("Double_jump")
			player.velocity.y = LEDGE_JUMP_VELOCITY
			can_dash = true
			is_sprinting = false
			
		STATE.WALL_SLIDE:
			animated_sprite_2d.play("Wall_slide") # need wall slide animaiton
			player.velocity.y = 0
			can_double_jump = true
			can_dash = true
			is_sprinting = false
			
			
		STATE.WALL_JUMP:
			jump.play()
			animated_sprite_2d.play("Jumping")
			player.velocity.y = WALL_JUMP_VELOCITY
			set_facing_direction(-facing_direction)
			saved_position = player.position
			
			
		STATE.WALL_CLIMB:
			jump.play()
			animated_sprite_2d.play("Double_jump") # need wall_climb aniamtion
			player.velocity.y = WALL_CLIMB_VELOCITY
			saved_position = player.position
			
		STATE.DASH:
			dash.play()
			if dash_cool.time_left > 0:
				active_state = previous_state
				return
			animated_sprite_2d.play("Dash") # need dash animation
			player.velocity.y = 0
			set_facing_direction(signf(Input.get_axis("left", "right")))
			player.velocity.x = DASH_VELOCITY * facing_direction
			saved_position = player.position
			can_dash = previous_state == STATE.FLOOR or previous_state == STATE.WALL_SLIDE
			dash_jump_buffer = false
			
		STATE.TURNING:
			set_facing_direction(-facing_direction)
		
		STATE.KNOCKBACK:
			player.velocity.y = KNOCKBACK_VELOCITY_Y
			player.velocity.x = KNOCKBACK_VELOCITY_X * -facing_direction
		
func process_state(delta: float) -> void:
	match active_state:
		STATE.FALL:
			player.velocity.y = move_toward(player.velocity.y, FALL_VELOCITY, FALL_GRAVITY * delta)
			if is_sprinting and player.is_on_floor():
				handle_sprint(delta)
			else:
				handle_movement()
			
			if player.is_on_floor():
				switch_state(STATE.FLOOR)
			elif Input.is_action_just_pressed("ui_accept"):
				if buffer_timer_2.time_left > 0:
					switch_state(STATE.JUMP)
				elif can_double_jump:
					switch_state(STATE.DOUBLE_JUMP)
				else:
					switch_state(STATE.FLOAT)
					
			elif is_input_toward_facing() and is_ledge() and is_space():
				switch_state(STATE.LEDGE_CLIMB)
				
			elif is_input_toward_facing() and can_wall_slide():
				switch_state(STATE.WALL_SLIDE)
			elif Input.is_action_just_pressed("Sprinting") and can_dash:
				switch_state(STATE.DASH)
				
				
		STATE.FLOOR:
			if is_sprinting and player.is_on_floor():
				animated_sprite_2d.play("Running")
				handle_sprint(delta)
			else:
				if Input.get_axis("left", "right"):
					animated_sprite_2d.play("Walking")
				else:
					animated_sprite_2d.play("Idle")
				handle_movement()
		
			if not player.is_on_floor():
				switch_state(STATE.FALL)
			elif Input.is_action_just_pressed("ui_accept"):
				switch_state(STATE.JUMP)
			elif Input.is_action_just_pressed("Sprinting"):
				switch_state(STATE.DASH)
			elif is_sprinting and is_input_against_facing():
				switch_state(STATE.TURNING)
				
		STATE.JUMP, STATE.DOUBLE_JUMP, STATE.LEDGE_JUMP, STATE.WALL_JUMP:
			player.velocity.y = move_toward(player.velocity.y, 0, JUMP_DECCELERATION * delta)
			if active_state == STATE.WALL_JUMP:
				var distance = abs(player.position.x - saved_position.x)
				if distance >= WALL_JUMP_LENG or can_wall_slide():
					switch_state(STATE.JUMP)
				else:
					handle_movement(facing_direction)
					
					
			if is_sprinting and player.is_on_floor():
				handle_sprint(delta)
			elif active_state != STATE.WALL_JUMP:
				handle_movement()
			
			if Input.is_action_just_released("ui_accept") or player.velocity.y >= 0:
				player.velocity.y = 0
				switch_state(STATE.FALL)
			elif Input.is_action_just_pressed("ui_accept"):
				switch_state(STATE.DOUBLE_JUMP)
			elif Input.is_action_just_pressed("Sprinting") and can_dash:
				switch_state(STATE.DASH)
			match active_state:
				STATE.DOUBLE_JUMP:
					double_jump_animation_timer.start()
				
		STATE.FLOAT:
			player.velocity.y = move_toward(player.velocity.y, FLOAT_VELOCITY, FLOAT_GRAVITY * delta)
			handle_movement(0, WALK_VELOCITY, FLOAT_ACCEL * delta)
			
			if player.is_on_floor():
				switch_state(STATE.FLOOR)
			elif Input.is_action_just_released("ui_accept"):
				float_timer.start()
				switch_state(STATE.FALL)
			elif is_input_toward_facing() and is_ledge() and is_space():
				switch_state(STATE.LEDGE_CLIMB)
			elif is_input_toward_facing() and can_wall_slide():
				switch_state(STATE.WALL_SLIDE)
			elif Input.is_action_just_pressed("Sprinting") and can_dash:
				switch_state(STATE.DASH)
				
		STATE.LEDGE_CLIMB:
			is_sprinting = Input.is_action_pressed("Sprinting")
			if not animated_sprite_2d.is_playing():
				animated_sprite_2d.play("LedgeClimb")
				var offset := ledge_climb_offset()
				offset.x *= facing_direction
				player.position += offset
				switch_state(STATE.FLOOR)
			elif Input.is_action_just_pressed("ui_accept"):
				var progress := inverse_lerp(0, animated_sprite_2d.sprite_frames.get_frame_count("Jumping"), animated_sprite_2d.frame)
				var offset := ledge_climb_offset()
				offset.x *= facing_direction * progress
				player.position += offset
				switch_state(STATE.JUMP)
				
		STATE.WALL_SLIDE:
			player.velocity.y = move_toward(player.velocity.y, WALL_SLIDE_VELOCITY, WALL_SLIDE_GRAVITY * delta)
			handle_movement()
			
			if player.is_on_floor():
				switch_state(STATE.FLOOR)
			elif is_ledge() and is_space():
				switch_state(STATE.LEDGE_CLIMB)
			elif not can_wall_slide():
				switch_state(STATE.FALL)
			elif Input.is_action_just_pressed("ui_accept"):
				switch_state(STATE.WALL_JUMP)
			elif Input.is_action_just_pressed("Sprinting"):
				if is_input_toward_facing():
					switch_state(STATE.WALL_CLIMB)
				else:
					set_facing_direction(-facing_direction)
					switch_state(STATE.DASH)
				
		STATE.WALL_CLIMB:
			var distance = abs(player.position.y - saved_position.y)
			if distance >= WALL_CLIMB_LENG or player.is_on_ceiling():
				player.velocity.y = 0
				switch_state(STATE.WALL_SLIDE)
			elif is_ledge():
				switch_state(STATE.LEDGE_JUMP)
				
				
		STATE.DASH:
			is_sprinting = Input.is_action_pressed("Sprinting")
			dash_cool.start()
			if player.is_on_floor():
				buffer_timer_2.start()
			if Input.is_action_just_pressed("ui_accept"):
				dash_jump_buffer = true
			var distance := absf(player.position.x - saved_position.x)
			if distance >= DASH_LENG or signf(player.get_last_motion().x) != facing_direction:
				if dash_jump_buffer and buffer_timer_2.time_left > 0:
					switch_state(STATE.JUMP)
				elif player.is_on_floor():
					switch_state(STATE.FLOOR)
				else:
					switch_state(STATE.FALL)
			elif is_ledge() and is_space():
				switch_state(STATE.LEDGE_CLIMB)
			elif can_wall_slide():
				switch_state(STATE.WALL_SLIDE)
				
		STATE.TURNING:
			if signf(player.velocity.x) == facing_direction and is_input_against_facing():
				set_facing_direction(-facing_direction)
			handle_movement()
			
			if not player.is_on_floor():
				switch_state(STATE.FALL)
			elif not Input.is_action_pressed("Sprinting") or player.velocity.x * facing_direction >= SPRINT_VELOCITY:
				switch_state(STATE.FLOOR)
			elif Input.is_action_just_pressed("ui_accept"):
				animated_sprite_2d.play("Double_jump")
				is_sprinting = false
				switch_state(STATE.JUMP)
				
		STATE.KNOCKBACK:
			set_facing_direction(-facing_direction)
			handle_movement()
			if not player.is_on_floor():
				switch_state(STATE.FALL)
				
	if Input.is_action_just_pressed("zoom in"):
		if camera.zoom.x <= 5:
			camera.zoom.x += 1
			camera.zoom.y += 1
	if Input.is_action_just_pressed("zoom out"):
		if camera.zoom.x > 1:
			camera.zoom.x -= 1
			camera.zoom.y -= 1
			
	if Input.is_action_just_pressed("attack"):
		if attack_timer.time_left <= 0:
			attack.visible = true
			fire.play()
			attack.play("Attack")
			test.disabled = false
			attack_timer.start()
	if facing_direction != 0:
		if facing_direction == -1:
			if attack_timer.time_left <= 0:
				attack.flip_h = true
				attack.position.x = -26
				test.position.x = -26
		if facing_direction == 1:
			if attack.position.x == -26:
				if attack_timer.time_left <= 0:
					attack.flip_h = false
					attack.position.x = 22
					test.position.x = 22
	Global.attack_knockback_direction = facing_direction
	if Global.health < health:
		health = Global.health
		hit.play()
		update_hearts()
		switch_state(STATE.KNOCKBACK)
		overlay_red()
	elif Global.health > health:
		health = Global.health
		update_hearts()
		overlay_green()
	
	if health < Global.health:
		Global.health = health
		hit.play()
		update_hearts()
		overlay_red()
		
		
			
func handle_movement(input_direction: float = 0, horizontal_velocity: float = WALK_VELOCITY, step: float = WALK_VELOCITY) -> void:
	if input_direction == 0:
		input_direction = signf(Input.get_axis("left", "right"))
	set_facing_direction(input_direction)
	player.velocity.x = move_toward(player.velocity.x, input_direction * horizontal_velocity, step)
	

func handle_sprint(delta: float) -> void:
	handle_movement(facing_direction, SPRINT_VELOCITY, SPRINT_ACCEL * delta)
	is_sprinting = Input.is_action_pressed("Sprinting")
	
func set_facing_direction(direction: float) -> void:
	if direction:
		animated_sprite_2d.flip_h = direction < 0
		facing_direction = direction
		ledge_climber.position.x = direction * abs(ledge_climber.position.x)
		ledge_climber.target_position.x = direction * abs(ledge_climber.target_position.x)
		ledge_climber.force_raycast_update()
		wall_slide.position.x = direction * abs(wall_slide.position.x)
		wall_slide.target_position.x = direction * abs(wall_slide.target_position.x)
		wall_slide.force_raycast_update()
	
	
func is_input_toward_facing() -> bool:
	return signf(Input.get_axis("left", "right")) == facing_direction
	
func is_input_against_facing() -> bool:
	return signf(Input.get_axis("left", "right")) == -facing_direction
	
	
func is_ledge() -> bool:
	return not player.is_on_floor() and \
	player.is_on_wall_only() and \
	ledge_climber.is_colliding() and \
	ledge_climber.get_collision_normal().is_equal_approx(Vector2.UP)
	
func is_space() -> bool:
	ledgespace.global_position = ledge_climber.get_collision_point()
	ledgespace.force_raycast_update()
	return not ledgespace.is_colliding()
	
	
func ledge_climb_offset() -> Vector2:
	var shape := collision_shape_2d.shape
	if shape is RectangleShape2D:
		return Vector2(shape.size.x, -shape.size.y * 0.5)
	return Vector2.ZERO


func _on_double_jump_animation_timer_timeout() -> void:
	animated_sprite_2d.play("Jump_air")
	


func can_wall_slide() -> bool:
	return player.is_on_wall_only() and wall_slide.is_colliding()


func _on_attack_animation_finished() -> void:
	test.disabled = true
	attack.visible = false


func _on_modulate_timer_timeout() -> void:
	animated_sprite_2d.self_modulate = Color.WHITE

func update_hearts():
	for i in range(hearts_a.size()):
		var atlas = hearts_a[i].get_node("TextureRect").texture as AtlasTexture
		if i < health:
			atlas.region.position.x = FULL_HEART
		else:
			atlas.region.position.x = EMPTY_HEART
			
func overlay_red():
	color_rect.visible = true
	await get_tree().create_timer(0.15).timeout
	color_rect.visible = false

func overlay_green():
	color_rect_green.visible = true
	await get_tree().create_timer(0.15).timeout
	color_rect_green.visible = false
