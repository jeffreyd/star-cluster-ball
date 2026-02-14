extends Node2D

## Handles touch input for the slingshot shot mechanic.

signal ball_launched(ball: RigidBody2D)

const BALL_SCENE_PATH := "res://scenes/ball.tscn"
const MIN_DRAG := 20.0  # Minimum drag distance to register
const MAX_POWER := 2000.0  # Maximum impulse
const POWER_SCALE := 8.0  # Drag distance to power multiplier
const SERVE_Y := 1150.0  # Y position of serve line
const SERVE_X := 360.0  # Center X

var ball_scene: PackedScene
var is_dragging: bool = false
var drag_start: Vector2 = Vector2.ZERO
var drag_current: Vector2 = Vector2.ZERO
var active_ball: RigidBody2D = null
var can_shoot: bool = true

@onready var aim_line: Line2D = $AimLine
@onready var power_indicator: Sprite2D = $PowerIndicator


func _ready() -> void:
	ball_scene = load(BALL_SCENE_PATH)
	if aim_line:
		aim_line.visible = false
	if power_indicator:
		power_indicator.visible = false


func enable_shooting() -> void:
	can_shoot = true


func disable_shooting() -> void:
	can_shoot = false
	is_dragging = false
	if aim_line:
		aim_line.visible = false


func _input(event: InputEvent) -> void:
	if not can_shoot:
		return

	if GameManager.current_phase != GameManager.Phase.PLAYING and \
	   GameManager.current_phase != GameManager.Phase.OVERTIME:
		return

	if event is InputEventScreenTouch:
		if event.pressed:
			_start_drag(event.position)
		else:
			_end_drag(event.position)
	elif event is InputEventScreenDrag:
		_update_drag(event.position)

	# Mouse fallback for desktop testing
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_start_drag(event.position)
		elif not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_end_drag(event.position)
	elif event is InputEventMouseMotion and is_dragging:
		_update_drag(event.position)


func _start_drag(pos: Vector2) -> void:
	is_dragging = true
	drag_start = pos
	drag_current = pos
	if aim_line:
		aim_line.visible = true


func _update_drag(pos: Vector2) -> void:
	if not is_dragging:
		return
	drag_current = pos
	_update_aim_visual()


func _end_drag(pos: Vector2) -> void:
	if not is_dragging:
		return
	is_dragging = false
	if aim_line:
		aim_line.visible = false

	var drag_vec := drag_start - pos  # Opposite direction (slingshot)
	var drag_dist := drag_vec.length()

	if drag_dist < MIN_DRAG:
		return

	_fire_shot(drag_vec.normalized(), min(drag_dist * POWER_SCALE, MAX_POWER))


func _fire_shot(direction: Vector2, power: float) -> void:
	can_shoot = false

	# Spawn ball at serve position
	var ball: RigidBody2D = ball_scene.instantiate()
	ball.player = GameManager.current_player
	ball.position = Vector2(SERVE_X, SERVE_Y)

	get_tree().current_scene.get_node("Table/Balls").add_child(ball)

	# Launch it
	ball.launch(direction, power)
	ball_launched.emit(ball)

	# Wait for all balls to settle, then allow next turn
	_wait_for_settle(ball)


func _wait_for_settle(launched_ball: RigidBody2D) -> void:
	# Wait a moment for physics to start
	await get_tree().create_timer(0.3).timeout

	# Wait until all balls have settled
	var settle_check_count := 0
	while settle_check_count < 300:  # Max ~15 seconds wait
		await get_tree().create_timer(0.05).timeout
		settle_check_count += 1

		var all_settled := true
		var balls := get_tree().get_nodes_in_group("balls")
		for ball in balls:
			if is_instance_valid(ball) and ball is RigidBody2D:
				if not ball.is_snapped and ball.linear_velocity.length() > 3.0:
					all_settled = false
					break

		if all_settled:
			break

	# Small extra delay for visual clarity
	await get_tree().create_timer(0.3).timeout

	GameManager.shot_settled.emit()
	GameManager.next_turn()
	can_shoot = true


func _update_aim_visual() -> void:
	if not aim_line or not is_dragging:
		return

	var serve_pos := Vector2(SERVE_X, SERVE_Y)
	var drag_vec := drag_start - drag_current
	var power: float = min(drag_vec.length() * POWER_SCALE, MAX_POWER) / MAX_POWER

	# Draw line from serve position in the launch direction
	var direction := drag_vec.normalized()
	var line_length: float = power * 150.0

	aim_line.clear_points()
	aim_line.add_point(serve_pos)
	aim_line.add_point(serve_pos + direction * line_length)

	# Color based on power
	var color := Color(1.0, 1.0 - power, 0.0, 0.8)
	aim_line.default_color = color
	aim_line.width = 3.0 + power * 4.0
