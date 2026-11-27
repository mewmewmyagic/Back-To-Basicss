extends PlatformerState

func process(_delta: float) -> void:
	if body.wall_dir() and not body.is_on_floor():
		transition_request.emit("WallState")
	elif Input.is_action_just_pressed("Shift"):
		transition_request.emit("DashingState")

func physics_process(delta: float) -> void:
	var over_speed := body.input_dir.x == 0 or signf(body.velocity.x) == signf(body.input_dir.x) and absf(body.velocity.x) > body.walk_speed
	if not over_speed:
		body.velocity.x = move_toward(body.velocity.x, body.input_dir.x * body.run_speed, body.accel * 2 * delta)
	body.move_and_slide()
