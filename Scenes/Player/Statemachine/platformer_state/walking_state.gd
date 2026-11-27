extends PlatformerState

func enter() -> void:
	body.sprite.play("move")

func process(_delta: float) -> void:
	if body.input_dir.x == 0:
		transition_request.emit("IdleState")
	elif body.run_held:
		transition_request.emit("RunningState")

func physics_process(delta: float) -> void:
	body.velocity.x = move_toward(body.velocity.x, body.input_dir.x * body.walk_speed, body.accel * delta)
	body.move_and_slide()
