extends CharacterBody2D
class_name Chariot
signal first_move

@export var normal_speed := 200.0
@export var boost_speed := 200.0
@export var acceleration := 1000.0
@export var friction := 10.0
@export var rotation_speed := 280.0          # degrees per second
@export var boost_bump_force := 200.0
@export var boost_bump_friction := 10.0
@export var boost_cooldown := 0.5
@export var boost_buffer_time := 0.1         # replaces the old BoostCoyoteTimer

var enabled := true
var started := false
var boosting := false
var speed := 0.0

# CharacterBody2D already has a built-in `velocity`, so the car's own
# driving velocity is kept separate and combined right before moving.
var drive_velocity := Vector2.ZERO
var bump_velocity := Vector2.ZERO

var _cooldown_left := 0.0
var _buffer_left := 0.0
var _start_position := Vector2.ZERO
var _start_rotation := 90.0


func _ready() -> void:
	speed = normal_speed
	_start_position = position
	_start_rotation = rotation


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Space"):
		_try_boost()


func _try_boost() -> void:
	if not enabled:
		return

	if _cooldown_left <= 0.0:
		if not started:
			started = true
			first_move.emit()
		_boost()
	else:
		# Pressed during cooldown: remember it briefly and fire when ready
		_buffer_left = boost_buffer_time


func _boost() -> void:
	_cooldown_left = boost_cooldown
	_buffer_left = 0.0
	boosting = true
	drive_velocity *= 0.8
	bump_velocity = Vector2.UP.rotated(rotation) * boost_bump_force * 1.2


func _physics_process(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_buffer_left = maxf(_buffer_left - delta, 0.0)

	if _buffer_left > 0.0 and _cooldown_left <= 0.0 and enabled:
		_boost()

	if not started:
		return

	# Smoothly approach target speed (frame-rate independent)
	var target_speed := boost_speed if boosting else normal_speed
	speed = lerpf(target_speed, speed, exp(-15.0 * delta))

	bump_velocity = bump_velocity.lerp(Vector2.ZERO, 1.0 - exp(-boost_bump_friction * delta))

	if enabled:
		var steer := Input.get_axis("Left", "Right")
		rotation_degrees += steer * rotation_speed * delta

		# Always accelerating forward
		drive_velocity += Vector2.UP.rotated(rotation) * acceleration * delta
		drive_velocity = drive_velocity.limit_length(speed)
	else:
		drive_velocity = drive_velocity.lerp(Vector2.ZERO, 1.0 - exp(-friction * delta))

	velocity = drive_velocity + bump_velocity
	move_and_slide()

	if get_slide_collision_count() > 0:
		var normal := get_slide_collision(0).get_normal()
		drive_velocity = drive_velocity.bounce(normal) * 0.6
		bump_velocity = bump_velocity.bounce(normal) * 0.6


func disable() -> void:
	enabled = false
	boosting = false


func reset() -> void:
	enabled = true
	started = false
	boosting = false
	speed = normal_speed
	drive_velocity = Vector2.ZERO
	bump_velocity = Vector2.ZERO
	_cooldown_left = 0.0
	_buffer_left = 0.0
	position = _start_position
	rotation = _start_rotation
