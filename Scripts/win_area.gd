extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

# Fungsi yang berjalan setiap kali ada objek masuk ke area Spike
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		EventBus.player_won.emit()
