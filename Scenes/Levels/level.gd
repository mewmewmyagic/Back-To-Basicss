extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.toggle_timer.emit()
