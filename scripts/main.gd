extends Node2D

## Main scene controller

@onready var title_screen: CanvasLayer = $TitleScreen
@onready var hud: CanvasLayer = $HUD
@onready var shot_controller: Node2D = $ShotController
@onready var halftime_button: Button = $HUD/ContinueButton


func _ready() -> void:
	# Start on title screen
	hud.visible = false
	shot_controller.disable_shooting()

	title_screen.play_pressed.connect(_on_play)
	GameManager.match_phase_changed.connect(_on_phase_changed)

	if halftime_button:
		halftime_button.visible = false
		halftime_button.pressed.connect(_on_continue_halftime)


func _on_play() -> void:
	hud.visible = true
	GameManager.start_match()
	shot_controller.enable_shooting()


func _on_phase_changed(phase: String) -> void:
	match phase:
		"halftime":
			shot_controller.disable_shooting()
			if halftime_button:
				halftime_button.visible = true
		"playing", "overtime":
			shot_controller.enable_shooting()
			if halftime_button:
				halftime_button.visible = false
		"game_over":
			shot_controller.disable_shooting()


func _on_continue_halftime() -> void:
	if halftime_button:
		halftime_button.visible = false
	GameManager.start_second_half()
