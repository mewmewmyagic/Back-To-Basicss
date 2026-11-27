extends PlatformerState

func enter() -> void:
	body.sprite.play("jump")
	jump()

func process(_delta: float) -> void:
	if Input.is_action_just_released("Space"):
		body.velocity.y *= 0.2
	if body.consume_jump() and body.jumps <= body.double_jumps:
		jump()
	elif body.velocity.y >= 0.0:
		transition_request.emit("FallingState")
		
func physics_process(delta: float) -> void:
	body.velocity += body.get_gravity() * delta * 1.5
	
func jump() -> void:
	body.velocity.y = -body.jump_velocity
	body.jumps += 1
