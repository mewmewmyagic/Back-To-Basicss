extends RichTextLabel
class_name HighScoreTimer

var elapsed: float = 0.0

var on: bool = false

func _ready() -> void:
	EventBus.start_timer.connect(start_timer)
	EventBus.reset_level.connect(reset)

func _process(delta: float) -> void:
	if on:
		elapsed += delta
		text = "%02d:%02d.%02d" % [floori(elapsed / 60.0), int(elapsed) % 60, int(elapsed * 100) % 100]
	
	
func start_timer() -> void:
	on = true

func stop_timer() -> void:
	on = false

func reset() -> void:
	stop_timer()
	elapsed = 0.0
	text = "%02d:%02d.%02d" % [floori(elapsed / 60.0), int(elapsed) % 60, int(elapsed * 100) % 100]
