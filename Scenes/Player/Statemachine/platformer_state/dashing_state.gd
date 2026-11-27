extends PlatformerState

var _dash_timer: float = 0.0

func enter() -> void:
	body.accept_input = false
	body.sprite.scale.x *= -1
	body.sprite.play("dash")
	dash()
	_dash_timer = body.dash_time
	
func exit() -> void:
	body.accept_input = true
	body.sprite.scale.x *= -1
	body.velocity = Vector2.ZERO

func process(_delta: float) -> void:
	_dash_timer -= _delta
	if (_dash_timer <= 0.0):
		if body.is_on_floor():
			transition_request.emit("GroundedState")
		elif not body.is_on_floor():
			transition_request.emit("AirborneState")
			
func physics_process(_delta: float) -> void:
	body.move_and_slide()

func dash() -> void:
	body.velocity.x = body.facing_dir * body.dash_velocity
	body.velocity.y = 0
