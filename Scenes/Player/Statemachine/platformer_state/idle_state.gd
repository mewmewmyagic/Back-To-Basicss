extends PlatformerState

func enter() -> void:
	body.sprite.play("default")

func process(_delta: float) -> void:
	if body.input_dir.x != 0:
		transition_request.emit("WalkingState")

func physics_process(delta: float) -> void:
	body.velocity.x = move_toward(body.velocity.x, 0.0, body.deaccel * delta)
	body.move_and_slide()
