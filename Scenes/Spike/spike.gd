extends Area2D


# Dipanggil saat node pertama kali masuk ke scene
func _ready() -> void:
	# Otomatis hubungkan signal tabrakan saat game mulai
	body_entered.connect(_on_body_entered)

# Fungsi yang berjalan setiap kali ada objek masuk ke area Spike
func _on_body_entered(body: Node2D) -> void:
	# Cek apakah objek yang nabrak (Player) punya fungsi die()
	if body.has_method("die"):
		body.die()
