extends CanvasLayer

## Title screen with Play button

signal play_pressed

@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel


func _ready() -> void:
	if play_button:
		play_button.pressed.connect(_on_play)


func _on_play() -> void:
	play_pressed.emit()
	visible = false
