extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const TILE_SIZE = 64.0

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var facing_dir: Vector2 = Vector2.DOWN
var is_digging: bool = false
var dig_cooldown: float = 0.0
var anim_timer: float = 0.0
var anim_state: int = 0 # 0=Idle, 1=Walk, 2=Jump, 3=DigSide, 4=DigDown

@onready var sprite: Sprite2D = $Sprite2D
@onready var light: PointLight2D = $PointLight2D

signal on_dig_block(target_pos: Vector2, damage: int)

func _ready() -> void:
	# 2.5m radius = 2.5 * 64 = 160 pixels
	light.texture_scale = 160.0 / 256.0 # Assumes a 512x512 light texture, 512*scale/2 = 160 => scale = 160/256
	
	GameManager.game_over.connect(_on_game_over)

func _physics_process(delta: float) -> void:
	if GameManager.current_stamina <= 0:
		return
		
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle jetpack (continuous upward force instead of single jump).
	if Input.is_action_pressed("ui_up"):
		# Apply upward thrust
		velocity.y -= 1000.0 * delta
		# Cap max upward speed
		if velocity.y < JUMP_VELOCITY:
			velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED * (1.0 + (GameManager.move_speed_level - 1) * 0.2)
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Determine animation state
	if is_digging:
		if facing_dir == Vector2.DOWN:
			anim_state = 4 # DigDown
		else:
			anim_state = 3 # DigSide
	elif not is_on_floor():
		anim_state = 2
	elif direction != 0:
		anim_state = 1
	else:
		anim_state = 0
		
	# Animate
	anim_timer += delta
	if anim_timer > 0.15:
		anim_timer = 0.0
		var base_frame = anim_state * 4
		var current_local_frame = sprite.frame - base_frame
		if current_local_frame < 0 or current_local_frame >= 4:
			current_local_frame = 0 # reset if switching states
		else:
			current_local_frame = (current_local_frame + 1) % 4
		sprite.frame = base_frame + current_local_frame
		
	if Input.is_action_pressed("ui_down"):
		facing_dir = Vector2.DOWN
	elif Input.is_action_pressed("ui_up") and not is_on_floor():
		facing_dir = Vector2.UP
	elif direction:
		facing_dir = Vector2(direction, 0)
	else:
		facing_dir = Vector2.DOWN

	move_and_slide()
	
	# Clamp position so player cannot walk off the left/right generated map edges.
	# Chunk width is 12, Tile size is 64. Limits are approximately +/- 12 * 64 = 768.
	# We slightly reduce it to prevent hanging off the edge completely.
	position.x = clamp(position.x, -700.0, 700.0)
	
	# Update depth (Shift by 1 tile so ground is 0m)
	GameManager.current_depth = max(0, int((position.y - 64) / TILE_SIZE))
	
	# Light range upgrade
	var light_radius = 160.0 + (GameManager.vision_range_level - 1) * 32.0
	light.texture_scale = light_radius / 256.0

	handle_digging(delta)

func handle_digging(delta: float) -> void:
	# Prevent digging while jumping/flying
	if not is_on_floor():
		is_digging = false
		return
		
	if dig_cooldown > 0:
		dig_cooldown -= delta
		
	# Use 'ui_accept' (Space) or left click to dig
	var dig_input = Input.is_action_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	
	if dig_input and dig_cooldown <= 0:
		is_digging = true
		
		# Digging speed calculation (faster timer based on level)
		var dig_interval = 1.0 / (1.0 + (GameManager.dig_speed_level - 1) * 0.5)
		dig_cooldown = dig_interval
		
		GameManager.current_stamina -= 1
		
		var target_pos = position + facing_dir * (TILE_SIZE * 0.8)
		on_dig_block.emit(target_pos, GameManager.dig_power_level)
	elif not dig_input:
		is_digging = false

func _on_game_over():
	# Handle return to Title or Surface
	print("Game Over! Returns to Surface.")
	get_tree().change_scene_to_file("res://scenes/title/title.tscn")
