extends Area2D

## A Star Plate scoring zone with 4 slots for balls.

@export var zone_index: int = 0  # 0=Star#1, 1=Star#2, 2=Star#3
@export var plate_radius: float = 80.0

const SNAP_DELAY := 0.5  # Seconds after ball settles before snapping

var slot_positions: Array[Vector2] = []
var slot_balls: Array = [null, null, null, null]  # References to ball nodes

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var zone_label: Label = $ZoneLabel


func _ready() -> void:
	# Set up detection area
	var shape := CircleShape2D.new()
	shape.radius = plate_radius
	collision_shape.shape = shape

	collision_layer = 4  # Layer 3 = star plates
	collision_mask = 2  # Detect balls

	# Calculate slot positions (2x2 grid within the plate)
	var offset := 22.0
	slot_positions = [
		Vector2(-offset, -offset),
		Vector2(offset, -offset),
		Vector2(-offset, offset),
		Vector2(offset, offset),
	]

	# Connect signals
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Label
	_update_label()


func _update_label() -> void:
	if zone_label:
		var names := ["Star #1", "Star #2", "Star #3"]
		var pts := ["1pt", "2pt", "5pt"]
		zone_label.text = names[zone_index] + "\n" + pts[zone_index]


func _on_body_entered(body: Node2D) -> void:
	if body is RigidBody2D and body.has_method("snap_to_position"):
		# Start checking if this ball settles in us
		_watch_ball(body)


func _on_body_exited(body: Node2D) -> void:
	if body is RigidBody2D and body.has_method("snap_to_position"):
		var ball = body
		# Clean up slot reference if this ball was in our slots
		for i in range(4):
			if slot_balls[i] == ball:
				if ball.in_star_plate != zone_index:
					# Ball was already unsnapped via knockoff, just clear our reference
					slot_balls[i] = null
				elif ball.is_snapped:
					# Ball is still snapped but leaving (shouldn't happen normally)
					_remove_ball(ball)
				break


func _watch_ball(ball: Node2D) -> void:
	# Wait for ball to settle, then snap it
	await get_tree().create_timer(SNAP_DELAY).timeout

	if not is_instance_valid(ball):
		return

	# Check if ball is still in our area and has slowed down
	if not _is_ball_in_range(ball):
		return

	# Wait more if still moving
	var attempts := 0
	while attempts < 20 and is_instance_valid(ball):
		if ball.linear_velocity.length() < 8.0:
			break
		await get_tree().create_timer(0.1).timeout
		attempts += 1

	if not is_instance_valid(ball):
		return

	if not _is_ball_in_range(ball):
		return

	# Find empty slot
	var slot := _find_empty_slot()
	if slot == -1:
		return  # All slots full, ball bounces away naturally

	# Snap ball into slot
	var target_pos := global_position + slot_positions[slot]
	ball.snap_to_position(target_pos)
	ball.in_star_plate = zone_index
	ball.plate_slot = slot
	slot_balls[slot] = ball

	# Register with game manager for scoring
	var points := GameManager.register_ball_in_plate(zone_index, ball.player, slot)

	# Show floating score
	if points > 0:
		_show_score_popup(points, ball.player, target_pos)


func _remove_ball(ball: Node2D) -> void:
	for i in range(4):
		if slot_balls[i] == ball:
			slot_balls[i] = null
			GameManager.remove_ball_from_plate(zone_index, i)
			ball.unsnap()
			break


func _find_empty_slot() -> int:
	for i in range(4):
		if slot_balls[i] == null or not is_instance_valid(slot_balls[i]):
			slot_balls[i] = null
			return i
	return -1


func _is_ball_in_range(ball: Node2D) -> bool:
	var dist := global_position.distance_to(ball.global_position)
	return dist < plate_radius * 1.2


func _show_score_popup(points: int, player: int, pos: Vector2) -> void:
	var popup := Label.new()
	popup.text = "+" + str(points)
	popup.add_theme_font_size_override("font_size", 28)
	popup.add_theme_color_override("font_color", GameManager.get_player_color(player))
	popup.global_position = pos + Vector2(-20, -40)
	popup.z_index = 100
	get_tree().current_scene.add_child(popup)

	var tween := create_tween()
	tween.tween_property(popup, "position:y", popup.position.y - 60, 0.8)
	tween.parallel().tween_property(popup, "modulate:a", 0.0, 0.8)
	tween.tween_callback(popup.queue_free)
