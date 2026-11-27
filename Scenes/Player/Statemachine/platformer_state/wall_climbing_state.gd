extends PlatformerState

func physics_process(delta: float) -> void:
	body.velocity.y = body.input_dir.y * body.walk_speed
