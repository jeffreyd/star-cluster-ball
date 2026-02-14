extends CanvasLayer

## In-game heads-up display showing scores, timer, turn indicator.

@onready var red_score_label: Label = $TopBar/RedScore
@onready var blue_score_label: Label = $TopBar/BlueScore
@onready var timer_label: Label = $TopBar/Timer
@onready var turn_indicator: Label = $TurnIndicator
@onready var half_label: Label = $TopBar/HalfLabel
@onready var combo_label: Label = $ComboLabel
@onready var center_message: Label = $CenterMessage


func _ready() -> void:
	GameManager.score_updated.connect(_on_score_updated)
	GameManager.turn_changed.connect(_on_turn_changed)
	GameManager.combo_scored.connect(_on_combo_scored)
	GameManager.full_star_achieved.connect(_on_full_star)
	GameManager.match_phase_changed.connect(_on_phase_changed)
	GameManager.match_ended.connect(_on_match_ended)

	if center_message:
		center_message.visible = false
	if combo_label:
		combo_label.visible = false

	_update_scores()


func _process(_delta: float) -> void:
	if GameManager.current_phase == GameManager.Phase.PLAYING or \
	   GameManager.current_phase == GameManager.Phase.OVERTIME:
		GameManager.time_remaining -= _delta
		if GameManager.time_remaining <= 0:
			GameManager.time_remaining = 0
			_on_timer_expired()
		_update_timer()


func _update_scores() -> void:
	if red_score_label:
		red_score_label.text = str(GameManager.scores[0])
	if blue_score_label:
		blue_score_label.text = str(GameManager.scores[1])


func _update_timer() -> void:
	if timer_label:
		var mins := int(GameManager.time_remaining) / 60
		var secs := int(GameManager.time_remaining) % 60
		timer_label.text = "%d:%02d" % [mins, secs]


func _on_score_updated(player: int, total: int) -> void:
	_update_scores()


func _on_turn_changed(player: int) -> void:
	if turn_indicator:
		var color_name := GameManager.get_player_name(player)
		turn_indicator.text = color_name + "'s Turn"
		turn_indicator.add_theme_color_override("font_color", GameManager.get_player_color(player))


func _on_combo_scored(player: int, zone: int, combo_n: int, points: int) -> void:
	if combo_label:
		combo_label.text = "COMBO x" + str(combo_n) + "! +" + str(points)
		combo_label.add_theme_color_override("font_color", GameManager.get_player_color(player))
		combo_label.visible = true
		await get_tree().create_timer(1.5).timeout
		if combo_label:
			combo_label.visible = false


func _on_full_star(player: int, zone: int, bonus: int) -> void:
	_show_center_message("FULL STAR!\n+" + str(bonus) + " Bonus!", GameManager.get_player_color(player), 2.0)


func _on_phase_changed(phase: String) -> void:
	match phase:
		"playing":
			if half_label:
				if GameManager.is_overtime:
					half_label.text = "OT"
				else:
					half_label.text = "H" + str(GameManager.current_half)
		"halftime":
			_show_center_message("HALFTIME", Color.WHITE, 0.0)
		"overtime":
			if half_label:
				half_label.text = "OT"
			_show_center_message("OVERTIME\nSudden Death!", Color.YELLOW, 2.0)


func _on_match_ended(winner: int) -> void:
	if winner >= 0:
		var name := GameManager.get_player_name(winner)
		_show_center_message(name + " WINS!\n" + str(GameManager.scores[0]) + " - " + str(GameManager.scores[1]),
			GameManager.get_player_color(winner), 0.0)
	else:
		_show_center_message("TIE!", Color.WHITE, 0.0)


func _on_timer_expired() -> void:
	if GameManager.current_phase == GameManager.Phase.PLAYING:
		if GameManager.current_half == 1:
			GameManager.start_halftime()
		else:
			# End of regulation
			if GameManager.scores[0] == GameManager.scores[1]:
				GameManager.start_overtime()
			else:
				GameManager.end_match()
	elif GameManager.current_phase == GameManager.Phase.OVERTIME:
		GameManager.end_match()


func _show_center_message(text: String, color: Color, duration: float) -> void:
	if center_message:
		center_message.text = text
		center_message.add_theme_color_override("font_color", color)
		center_message.visible = true
		if duration > 0:
			await get_tree().create_timer(duration).timeout
			if center_message:
				center_message.visible = false
