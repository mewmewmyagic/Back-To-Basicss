class_name PlatformerPlayer
extends CharacterBody2D

@export_group("Movement")
@export var walk_speed: float = 225
@export var run_speed: float = 450
@export var accel: float = 1200
@export var deaccel: float = 1200
@export var terminal_vel: float = 450

@export_group("Jumping")
@export var jump_velocity: float = 600
@export var double_jumps: int = 1
@export var coyote_time: float = 0.05
@export var jump_buffer_time: float = 0.05

@export_group("Dash")
@export var dash_time: float = 0.2
@export var dash_velocity: float = 600

@export_group("Nodes")
@export var wall_ray: RayCast2D
@export var sprite: AnimatedSprite2D

# Read by the states
var input_dir := Vector2.ZERO
var run_held := false
var facing_dir := 1
var jumps := 0

# Internal
var _jump_buffer := 0.0
var accept_input := true
var _last_x := 0.0   # most recently pressed horizontal direction
var _last_y := 0.0   # most recently pressed vertical direction


# --- lifecycle ---------------------------------------------------------------

func _process(delta: float) -> void:
	_update_input()
	_update_facing()
	_update_jump_buffer(delta)


func _input(event: InputEvent) -> void:
	# Remember which direction was pressed last, for when both are held
	if event.is_action_pressed("Left"):
		_last_x = -1.0
	elif event.is_action_pressed("Right"):
		_last_x = 1.0
	if event.is_action_pressed("Up"):
		_last_y = -1.0
	elif event.is_action_pressed("Down"):
		_last_y = 1.0

	if event.is_action_pressed("Space"):
		_jump_buffer = jump_buffer_time

# --- input -------------------------------------------------------------------

func _update_input() -> void:
	input_dir.x = _axis("Left", "Right", _last_x)
	input_dir.y = _axis("Up", "Down", _last_y)


## Like Input.get_axis, but if both directions are held the newest one wins.
func _axis(negative: StringName, positive: StringName, newest: int) -> int:
	if Input.is_action_pressed(negative) and Input.is_action_pressed(positive):
		return newest
	return int(Input.get_axis(negative, positive))


# --- facing ------------------------------------------------------------------

func _update_facing() -> void:
	if accept_input:
		if input_dir.x != 0:
			facing_dir = int(signf(input_dir.x))
		sprite.flip_h = not facing_dir < 0   # flip_h?

func wall_dir() -> int:
	wall_ray.target_position.x = absf(wall_ray.target_position.x) * facing_dir
	wall_ray.force_raycast_update()
	return facing_dir if wall_ray.is_colliding() else 0
	
	
# --- jump buffer -------------------------------------------------------------

func _update_jump_buffer(delta: float) -> void:
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)


## True once if jump was pressed within the buffer window.
func consume_jump() -> bool:
	if _jump_buffer > 0.0:
		_jump_buffer = 0.0
		return true
	return false
