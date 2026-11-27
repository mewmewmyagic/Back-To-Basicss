extends RichTextLabel

var elapsed: float = 0.0

var on: bool = false

func _ready() -> void:
	EventBus.toggle_timer.connect(toggle_time)

func _process(delta: float) -> void:
	if on:
		elapsed += delta
		text = "%02d:%02d.%02d" % [floori(elapsed / 60.0), int(elapsed) % 60, int(elapsed * 100) % 100]
	
func toggle_time() -> void:
	on = not on
