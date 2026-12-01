extends CharacterBody2D
class_name ChariotBot

## AI chariot that drives toward the player.
## The target is only *sampled* every `think_interval` seconds (position + velocity).
## Between samples the bot extrapolates where the target is, leads it, and
## corrects for its own sliding, all with cheap per-frame math.

@export var target: Chariot             # leave empty to auto-find a node in the "player" group

# --- AI ---
@export var think_interval := 0.25           # seconds between target samples
@export var think_jitter := 0.1              # random extra delay so bots don't all sample on the same frame
@export var max_lead_time := 1.0             # cap on how far ahead to predict the target (seconds)
@export var velocity_correction := 0.5       # 0 = aim straight at target, higher = fight own sideways drift harder
@export var corner_slowdown := 0.5           # fraction of speed kept when facing away from the target
@export var speed_smoothing := 4.0           # how quickly the bot brakes / speeds back up

# --- Movement (same model as Chariot) ---
@export var speed := 180.0
@export var acceleration := 1000.0
@export var friction := 10.0
@export var grip := 10.0
@export var collision_bounce := 0.6

@export var wheelbase := 24.0
@export var max_steer_angle := 35.0          # degrees
@export var rotation_speed := 140.0          # max turn rate, degrees per second

var enabled := false
var drive_velocity := Vector2.ZERO

var _has_target := false
var _target_pos := Vector2.ZERO              # target position at last sample
var _target_vel := Vector2.ZERO              # target velocity at last sample
var _since_sample := 0.0
var _think_left := 0.0

var _current_max_speed := 0.0
var _start_position := Vector2.ZERO
var _start_rotation := 0.0


func _ready() -> void:
	_start_position = position
	_start_rotation = rotation
	_current_max_speed = speed
	_think_left = randf_range(0.0, think_interval)  # stagger first sample across bots
	
	EventBus.reset_level.connect(reset)
	EventBus.level_started.connect(start_chase)


func _physics_process(delta: float) -> void:
	_update_thinking(delta)

	if enabled:
		_drive(delta)
	else:
		_coast(delta)

	velocity = drive_velocity
	move_and_slide()
	_handle_collision()


# ---------------------------------------------------------------------------
# AI: sensing (infrequent)
# ---------------------------------------------------------------------------

func _update_thinking(delta: float) -> void:
	_since_sample += delta
	_think_left -= delta
	if _think_left > 0.0:
		return
	_think_left = think_interval + randf_range(0.0, think_jitter)
	_sample_target()


func _sample_target() -> void:
	var t := _get_target()
	if t == null:
		_has_target = false
		return

	var new_pos := t.global_position
	if t is CharacterBody2D:
		_target_vel = (t as CharacterBody2D).velocity
	elif _has_target and _since_sample > 0.0:
		_target_vel = (new_pos - _target_pos) / _since_sample  # estimate from movement
	else:
		_target_vel = Vector2.ZERO

	_target_pos = new_pos
	_since_sample = 0.0
	_has_target = true


func _get_target() -> Node2D:
	if not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("Player") as Chariot
	return target


# ---------------------------------------------------------------------------
# AI: aiming (every frame, cheap)
# ---------------------------------------------------------------------------

# Direction toward where the target is expected to be.
func _get_aim_dir() -> Vector2:
	if not _has_target:
		return _heading()
	var to_target := _predict_target_pos() - global_position
	if to_target.length_squared() < 0.001:
		return _heading()
	return to_target.normalized()


func _predict_target_pos() -> Vector2:
	# Where the target is now (extrapolated from the last sample)...
	var current := _target_pos + _target_vel * _since_sample
	# ...and where it will be by the time we get there.
	var lead_time := minf(global_position.distance_to(current) / maxf(speed, 1.0), max_lead_time)
	return current + _target_vel * lead_time


# Direction to actually steer: the aim direction minus our own sideways slide,
# so the bot counters drift instead of overshooting.
func _get_steer_dir(aim_dir: Vector2) -> Vector2:
	var corrected := aim_dir * speed - drive_velocity * velocity_correction
	if corrected.length_squared() < 1.0:
		return aim_dir
	return corrected.normalized()


# Steering input in [-1, 1], like Input.get_axis("Left", "Right")
func _get_steer_input(steer_dir: Vector2) -> float:
	var angle_diff := _heading().angle_to(steer_dir)
	return clampf(angle_diff / deg_to_rad(max_steer_angle), -1.0, 1.0)


# Brake when not facing the target, speed back up when lined up.
func _update_speed_limit(aim_dir: Vector2, delta: float) -> void:
	var alignment := clampf(_heading().dot(aim_dir), 0.0, 1.0)
	var target_speed := speed * lerpf(corner_slowdown, 1.0, alignment)
	_current_max_speed = lerpf(target_speed, _current_max_speed, exp(-speed_smoothing * delta))


# ---------------------------------------------------------------------------
# Driving
# ---------------------------------------------------------------------------

func _drive(delta: float) -> void:
	var aim_dir := _get_aim_dir()
	_update_speed_limit(aim_dir, delta)
	_steer(_get_steer_dir(aim_dir), delta)
	_apply_grip(delta)
	_accelerate(delta)


func _coast(delta: float) -> void:
	drive_velocity = drive_velocity.lerp(Vector2.ZERO, 1.0 - exp(-friction * delta))


# Ackermann (bicycle model): heading change comes from the front wheel angle
# and forward speed.
func _steer(steer_dir: Vector2, delta: float) -> void:
	var steer_angle := deg_to_rad(max_steer_angle) * _get_steer_input(steer_dir)
	var forward_speed := drive_velocity.dot(_heading())
	var turn_rate := forward_speed / wheelbase * tan(steer_angle)
	var max_turn := deg_to_rad(rotation_speed)
	rotation += clampf(turn_rate, -max_turn, max_turn) * delta


func _apply_grip(delta: float) -> void:
	var side_dir := _heading().orthogonal()
	var side_speed := drive_velocity.dot(side_dir)
	drive_velocity -= side_dir * side_speed * (1.0 - exp(-grip * delta))


func _accelerate(delta: float) -> void:
	drive_velocity += _heading() * acceleration * delta
	drive_velocity = drive_velocity.limit_length(_current_max_speed)


func _handle_collision() -> void:
	for i in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		drive_velocity = drive_velocity.slide(normal)

func _heading() -> Vector2:
	return Vector2.UP.rotated(rotation)


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

func disable() -> void:
	enabled = false

func start_chase() -> void:
	enabled = true

func reset() -> void:
	disable()
	drive_velocity = Vector2.ZERO
	_current_max_speed = speed
	_has_target = false
	_since_sample = 0.0
	position = _start_position
	rotation = _start_rotation
	_think_left = randf_range(0.0, think_interval)
