extends PlatformerState

func enter() -> void:
	body.sprite.play("fall")

func process(_delta: float) -> void:
	if body.is_on_floor():
		transition_request.emit("IdleState")
	elif body.consume_jump() and body.jumps <= body.double_jumps:
		transition_request.emit("JumpingState")
		
func physics_process(delta: float) -> void:
	if body.velocity.y < body.terminal_vel:
		body.velocity += body.get_gravity() * delta * 2
