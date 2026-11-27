extends PlatformerState

var coyote_timer := 0.0

func enter() -> void:
	body.jumps = 0
	coyote_timer = 0.0

func process(delta: float) -> void:
	if body.is_on_floor():
		coyote_timer = 0.0
	else:
		coyote_timer += delta

	if body.consume_jump():
		transition_request.emit("JumpingState")
	elif coyote_timer > body.coyote_time:
		transition_request.emit("FallingState")
	elif Input.is_action_just_pressed("Shift"):
		transition_request.emit("DashingState")
	elif body.wall_dir() and body.input_dir.y:
		transition_request.emit("WallState")
