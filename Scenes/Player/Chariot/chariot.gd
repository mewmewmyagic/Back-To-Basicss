extends CharacterBody2D
class_name Chariot

signal first_move
signal died
signal drift_started
signal drift_ended

# --- Movement ---
@export var normal_speed := 200.0
@export var boost_speed := 200.0
@export var acceleration := 1000.0
@export var friction := 10.0
@export var speed_smoothing := 15.0
@export var collision_bounce := 0.6          # fraction of drive velocity kept after a hit

# --- Steering ---
@export var wheelbase := 24.0                # distance between front and rear axles (bigger = wider turns)
@export var max_steer_angle := 35.0          # degrees, front wheel angle at full steer
@export var rotation_speed := 140.0          # max turn rate, degrees per second

# --- Boost ---
@export var boost_bump_force := 200.0
@export var boost_bump_friction := 10.0
@export var boost_cooldown := 0.5
@export var boost_buffer_time := 0.1

# --- Drift ---
@export var normal_grip := 10.0              # how fast sideways speed is killed when gripping
@export var drift_grip := 1.0                # same, while drifting (lower = slidier)
@export var drift_start_speed := 80.0        # sideways speed that starts a drift
@export var drift_end_speed := 30.0          # sideways speed below which the drift ends

@export var gallop_sound: AudioStreamPlayer

var enabled := true
var started := false
var boosting := false
var drifting := false
var speed := 0.0

# CharacterBody2D already has a built-in `velocity`, so the car's own
# driving velocity is kept separate and combined right before moving.
var drive_velocity := Vector2.ZERO
var bump_velocity := Vector2.ZERO

var _cooldown_left := 0.0
var _buffer_left := 0.0
var _start_position := Vector2.ZERO
var _start_rotation := 0.0


func _ready() -> void:
	speed = normal_speed
	_start_position = position
	_start_rotation = rotation
	gallop_sound.bus = "SFX"
	
	EventBus.reset_level.connect(reset)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Space"):
		_try_boost()


func _physics_process(delta: float) -> void:
	_update_boost_timers(delta)
	if not started:
		return

	_update_speed(delta)
	_decay_bump(delta)

	if enabled:
		_drive(delta)
	else:
		_coast(delta)

	velocity = drive_velocity + bump_velocity
	move_and_slide()
	_handle_collision()


# ---------------------------------------------------------------------------
# Driving
# ---------------------------------------------------------------------------

func _drive(delta: float) -> void:
	_play_gallop()
	_steer(delta)
	_update_drift()
	_apply_grip(delta)
	_accelerate(delta)
	_handle_collision()


func _coast(delta: float) -> void:
	drive_velocity = drive_velocity.lerp(Vector2.ZERO, 1.0 - exp(-friction * delta))


func _update_speed(delta: float) -> void:
	var target_speed := boost_speed if boosting else normal_speed
	speed = lerpf(target_speed, speed, exp(-speed_smoothing * delta))


func _accelerate(delta: float) -> void:
	drive_velocity += _heading_dir() * acceleration * delta
	drive_velocity = drive_velocity.limit_length(speed)


# Ackermann (bicycle model): heading change comes from the front wheel angle
# and forward speed.
func _steer(delta: float) -> void:
	var steer_angle := deg_to_rad(max_steer_angle) * Input.get_axis("Left", "Right")
	var forward_speed := drive_velocity.dot(_heading_dir())
	var turn_rate := forward_speed / wheelbase * tan(steer_angle)
	var max_turn := deg_to_rad(rotation_speed)
	rotation += clampf(turn_rate, -max_turn, max_turn) * delta


# ---------------------------------------------------------------------------
# Drift
# ---------------------------------------------------------------------------

func _update_drift() -> void:
	var side_speed := absf(_side_speed())
	if drifting and side_speed < drift_end_speed:
		_set_drifting(false)
	elif not drifting and side_speed > drift_start_speed:
		_set_drifting(true)


func _apply_grip(delta: float) -> void:
	var grip := drift_grip if drifting else normal_grip
	var side_dir := _side_dir()
	drive_velocity -= side_dir * _side_speed() * (1.0 - exp(-grip * delta))


func _set_drifting(value: bool) -> void:
	if drifting == value:
		return
	drifting = value
	if drifting:
		drift_started.emit()
	else:
		drift_ended.emit()


# ---------------------------------------------------------------------------
# Boost
# ---------------------------------------------------------------------------

func _try_boost() -> void:
	if not enabled:
		return

	if _cooldown_left > 0.0:
		# Pressed during cooldown: remember it briefly and fire when ready
		_buffer_left = boost_buffer_time
		return

	if not started:
		_start()
	_boost()


func _boost() -> void:
	_cooldown_left = boost_cooldown
	_buffer_left = 0.0
	boosting = true
	drive_velocity *= 0.8
	bump_velocity = _heading_dir() * boost_bump_force * 1.2


func _update_boost_timers(delta: float) -> void:
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	_buffer_left = maxf(_buffer_left - delta, 0.0)

	if enabled and _buffer_left > 0.0 and _cooldown_left <= 0.0:
		_boost()


func _decay_bump(delta: float) -> void:
	bump_velocity = bump_velocity.lerp(Vector2.ZERO, 1.0 - exp(-boost_bump_friction * delta))


# ---------------------------------------------------------------------------
# Collision
# ---------------------------------------------------------------------------

func _handle_collision() -> void:
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		drive_velocity = drive_velocity.slide(normal)
		bump_velocity = bump_velocity.slide(normal)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _heading_dir() -> Vector2:
	return Vector2.UP.rotated(rotation)


func _side_dir() -> Vector2:
	return _heading_dir().orthogonal()


func _side_speed() -> float:
	return drive_velocity.dot(_side_dir())


func _play_gallop() -> void:
	if not gallop_sound.playing:
		gallop_sound.pitch_scale = randf_range(0.9, 1.1)
		gallop_sound.play()


func _start() -> void:
	started = true
	EventBus.level_started.emit()
	EventBus.start_timer.emit()


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func disable() -> void:
	gallop_sound.stop()
	enabled = false
	boosting = false
	_set_drifting(false)


func die() -> void:
	died.emit()
	disable()


func reset() -> void:
	enabled = true
	started = false
	boosting = false
	_set_drifting(false)
	speed = normal_speed
	drive_velocity = Vector2.ZERO
	bump_velocity = Vector2.ZERO
	_cooldown_left = 0.0
	_buffer_left = 0.0
	position = _start_position
	rotation = _start_rotation
