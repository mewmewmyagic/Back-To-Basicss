extends Control

@export var music_slider: HSlider
@export var sfx_slider: HSlider
@export var back_button: Button

@export var music_val_label: Label
@export var sfx_val_label: Label

var music_bus := AudioServer.get_bus_index("Music")
var sfx_bus := AudioServer.get_bus_index("SFX")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

	music_slider.value = db_to_linear(
	AudioServer.get_bus_volume_db(music_bus)
	)
	music_val_label.text = str(int(music_slider.value * 100))

	sfx_slider.value = db_to_linear(
		AudioServer.get_bus_volume_db(sfx_bus)
	)
	sfx_val_label.text = str(int(sfx_slider.value * 100))

	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	back_button.pressed.connect(back_button_pressed)

func _on_music_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(music_bus, linear_to_db(value))
	music_val_label.text = str(int(value * 100))

func _on_sfx_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(value * 0.1))
	sfx_val_label.text = str(int(value * 100))
	
func back_button_pressed() -> void:
	MenuManager.close_menu()
