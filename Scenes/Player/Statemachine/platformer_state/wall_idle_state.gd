extends PlatformerState

func enter() -> void:
	body.sprite.play("wall")

func physics_process(delta: float) -> void:
	body.velocity.y = move_toward(body.velocity.x, 0.0, body.deaccel * delta)
	body.move_and_slide()
