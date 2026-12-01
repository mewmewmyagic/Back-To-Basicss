extends Node

@export var player: Chariot
@export var timer: HighScoreTimer
@export var cam: Cam


@export_file("*.tscn") var next_level: String

var level_completed: bool = false

func _ready() -> void:
	player.died.connect(_on_player_died)
	EventBus.player_won.connect(_on_player_win)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Reload"):
		_reload_level()
	if level_completed and event.is_action_pressed("Space"):
		SceneLoader.load_scene(next_level)

func _reload_level() -> void:
	level_completed = false
	SfxManager.stop_bus()
	EventBus.reset_level.emit()
	
	
func _on_player_died() -> void:
	timer.stop_timer()
	
func _on_player_win() -> void:
	level_completed = true
	timer.stop_timer()
	player.disable()
	
