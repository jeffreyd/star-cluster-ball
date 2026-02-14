extends RigidBody2D

## A single ball that can be pushed up the inclined table.

@export var player: int = 0  # 0 = red, 1 = blue
@export var ball_radius: float = 18.0

const INCLINE_FORCE := 60.0  # Incline pulling balls downward
const SETTLE_THRESHOLD := 5.0  # Speed below which ball is "settled"
const REMOVE_Y_THRESHOLD := 1350.0  # Below this Y, ball rolls off table

var is_settled: bool = false
var settled_frames: int = 0
var in_star_plate: int = -1  # Which zone (-1 = none)
var plate_slot: int = -1  # Which slot in the zone
var is_snapped: bool = false

@onready var visual: Node2D = $Visual
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	# Set up collision shape
	var shape := CircleShape2D.new()
	shape.radius = ball_radius
	collision_shape.shape = shape

	# Set collision layers: ball layer
	collision_layer = 2  # Layer 2 = balls
	collision_mask = 1 | 2  # Collide with walls (1) and other balls (2)

	# Physics material for bounciness
	var mat := PhysicsMaterial.new()
	mat.bounce = 0.3
	mat.friction = 0.3
	physics_material_override = mat

	# Set ball color
	update_color()

	# Disable default gravity (we apply our own incline force)
	gravity_scale = 0.0
	# Use built-in linear damping for rolling friction instead of manual velocity multiply
	linear_damp = 0.5

	contact_monitor = true
	max_contacts_reported = 4


func update_color() -> void:
	if visual:
		visual.ball_color = GameManager.get_player_color(player)
		visual.queue_redraw()


func _physics_process(delta: float) -> void:
	if is_snapped:
		return

	# Apply incline force (balls slide "down" the table, which is +Y in our coordinate system)
	apply_central_force(Vector2(0, INCLINE_FORCE) * mass)

	# Check for collisions with snapped balls
	if linear_velocity.length() > 20.0:
		_check_snapped_ball_collisions()

	# Check if ball has settled
	if linear_velocity.length() < SETTLE_THRESHOLD:
		settled_frames += 1
		if settled_frames > 30:  # ~0.5 seconds of being still
			if not is_settled:
				is_settled = true
				_on_settled()
	else:
		settled_frames = 0
		is_settled = false

	# Remove ball if it rolls off the bottom
	if global_position.y > REMOVE_Y_THRESHOLD:
		_on_rolled_off()


func _on_settled() -> void:
	# The star plate detection is handled by the StarPlate area nodes
	pass


func _on_rolled_off() -> void:
	# If we were in a plate, free the slot
	if in_star_plate >= 0 and plate_slot >= 0:
		GameManager.remove_ball_from_plate(in_star_plate, plate_slot)
	queue_free()


func snap_to_position(target: Vector2) -> void:
	## Lock ball into a star plate slot (target is global position)
	is_snapped = true
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	freeze = true
	global_position = target


func unsnap() -> void:
	## Release ball from a star plate slot (when knocked out)
	is_snapped = false
	freeze = false
	is_settled = false
	settled_frames = 0
	in_star_plate = -1
	plate_slot = -1


func _handle_knockoff(direction: Vector2, strength: float) -> void:
	## Called deferred when a moving ball hits this snapped ball
	# First notify the star plate to release us
	var old_plate := in_star_plate
	var old_slot := plate_slot
	if old_plate >= 0 and old_slot >= 0:
		GameManager.remove_ball_from_plate(old_plate, old_slot)
		# Find and notify the star plate node
		var plates := get_tree().get_nodes_in_group("star_plates")
		for plate in plates:
			if plate.zone_index == old_plate:
				for i in range(4):
					if plate.slot_balls[i] == self:
						plate.slot_balls[i] = null
						break

	unsnap()
	apply_central_impulse(direction * strength)


func launch(direction: Vector2, power: float) -> void:
	## Push the ball with given direction and power
	var force := direction * power
	apply_central_impulse(force)


func _check_snapped_ball_collisions() -> void:
	## Check if this moving ball is overlapping any snapped (frozen) balls
	var my_speed := linear_velocity.length()
	var balls := get_tree().get_nodes_in_group("balls")
	for node in balls:
		if node == self or not is_instance_valid(node):
			continue
		if not node is RigidBody2D:
			continue
		var other: RigidBody2D = node as RigidBody2D
		if not other.get("is_snapped"):
			continue
		var dist: float = global_position.distance_to(other.global_position)
		if dist < (ball_radius * 2.0) * 1.1:
			# Collision with snapped ball — knock it off
			var knockoff_dir: Vector2 = (other.global_position - global_position).normalized()
			var knockoff_strength: float = my_speed * 0.6
			# Reduce our own speed
			linear_velocity *= 0.4
			other.call("_handle_knockoff", knockoff_dir, knockoff_strength)
