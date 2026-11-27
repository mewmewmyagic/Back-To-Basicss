extends PlatformerState

const COYOTE_TIME := 0.1
const WALL_STICK_SPEED := 50.0

var coyote_timer := 0.0
var wall_dir := 0.0  # direction pointing INTO the wall

func enter() -> void:
	body.jumps = 0
	wall_dir = body.wall_dir()
	coyote_timer = COYOTE_TIME

func process(delta: float) -> void:
	if body.consume_jump():
		body.velocity.x = -wall_dir * body.jump_velocity / 2
		body.facing_dir = -wall_dir
		transition_request.emit("JumpingState")
	elif Input.is_action_just_pressed("Shift"):
		transition_request.emit("DashingState")
	elif body.input_dir.y != 0:
		transition_request.emit("WallClimbingState")
	elif body.is_on_floor():
		transition_request.emit("GroundedState")

func physics_process(delta: float) -> void:
	body.velocity.x = wall_dir * WALL_STICK_SPEED  # keeps the collision alive
	body.move_and_slide()

	if body.is_on_wall():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta
		if coyote_timer <= 0.0:
			transition_request.emit("FallingState")
