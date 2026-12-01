extends Camera2D
class_name Cam
@export var target: Node2D
@export var smooth_speed: float = 100.0

var init_pos: Vector2

func _ready() -> void:
	init_pos = target.position
	EventBus.reset_level.connect(reset)

func _process(delta: float) -> void:
	if target == null:
		return

	global_position = global_position.lerp(
		target.global_position,
		1.0 - exp(-smooth_speed * delta)
	)
	
func reset() -> void:
	position = init_pos
