extends StaticBody2D
class_name BreakableBlock

@export var max_health: int = 1
var current_health: int


func _ready() -> void:
	current_health = max_health


func destroy() -> void:
	if is_queued_for_deletion():
		return

	current_health -= 1

	# Ubah transparansi sesuai sisa darah
	modulate.a = float(current_health) / float(max_health)

	if current_health <= 0:
		_on_destroyed()


func _on_destroyed() -> void:
	queue_free()
