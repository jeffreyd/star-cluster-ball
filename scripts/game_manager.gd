extends Node

## Central game state manager (autoload singleton)

signal turn_changed(player: int)
signal score_updated(player: int, total: int)
signal combo_scored(player: int, zone: int, combo_n: int, points: int)
signal full_star_achieved(player: int, zone: int, bonus: int)
signal match_phase_changed(phase: String)
signal match_ended(winner: int)
signal shot_settled()

enum Phase { TITLE, PLAYING, HALFTIME, OVERTIME, GAME_OVER }

const HALF_DURATION := 360.0  # 6 minutes in seconds
const OVERTIME_DURATION := 180.0  # 3 minutes

# Star Plate config: zone index 0=Star#1, 1=Star#2, 2=Star#3
const BASE_POINTS := [1, 2, 5]
const COMBO_MULTIPLIERS := [1, 2, 5]
const SLOTS_PER_PLATE := 4

var current_phase: Phase = Phase.TITLE
var current_player: int = 0  # 0 = right/red, 1 = left/blue
var scores: Array[int] = [0, 0]
var time_remaining: float = HALF_DURATION
var current_half: int = 1
var is_overtime: bool = false

# Combo tracking: per player, which zone they last scored in and streak count
var combo_zone: Array[int] = [-1, -1]
var combo_streak: Array[int] = [0, 0]

# Star Plate occupancy: 3 zones x 4 slots, value = -1 (empty), 0 (player 0), 1 (player 1)
var plate_slots: Array = []

# Track total points scored per player per zone (for Full Star doubling)
var zone_points_scored: Array = []  # [zone][player] = total points

# Track if balls are still moving
var waiting_for_settle: bool = false


func _ready() -> void:
	reset_plates()


func reset_plates() -> void:
	plate_slots = []
	zone_points_scored = []
	for zone in range(3):
		var slots: Array[int] = []
		for s in range(SLOTS_PER_PLATE):
			slots.append(-1)
		plate_slots.append(slots)
		zone_points_scored.append([0, 0])


func start_match() -> void:
	scores = [0, 0]
	combo_zone = [-1, -1]
	combo_streak = [0, 0]
	current_player = 0
	current_half = 1
	is_overtime = false
	time_remaining = HALF_DURATION
	reset_plates()
	current_phase = Phase.PLAYING
	match_phase_changed.emit("playing")
	turn_changed.emit(current_player)


func start_halftime() -> void:
	current_phase = Phase.HALFTIME
	match_phase_changed.emit("halftime")


func start_second_half() -> void:
	current_half = 2
	time_remaining = HALF_DURATION
	current_phase = Phase.PLAYING
	match_phase_changed.emit("playing")
	turn_changed.emit(current_player)


func start_overtime() -> void:
	is_overtime = true
	time_remaining = OVERTIME_DURATION
	combo_zone = [-1, -1]
	combo_streak = [0, 0]
	reset_plates()
	current_phase = Phase.OVERTIME
	match_phase_changed.emit("overtime")
	turn_changed.emit(current_player)


func end_match() -> void:
	current_phase = Phase.GAME_OVER
	var winner: int
	if scores[0] > scores[1]:
		winner = 0
	elif scores[1] > scores[0]:
		winner = 1
	else:
		winner = -1  # tie (shouldn't happen after overtime)
	match_ended.emit(winner)
	match_phase_changed.emit("game_over")


func next_turn() -> void:
	current_player = 1 - current_player
	turn_changed.emit(current_player)


func register_ball_in_plate(zone: int, player: int, slot: int = -1) -> int:
	## Place a ball in a zone slot. Returns total points earned for this placement.
	if slot == -1:
		slot = find_empty_slot(zone)
	if slot == -1:
		return 0

	plate_slots[zone][slot] = player

	# Calculate points
	var points: int = 0

	# Base points
	var base: int = BASE_POINTS[zone]
	points += base

	# Combo
	if combo_zone[player] == zone:
		combo_streak[player] += 1
	else:
		combo_zone[player] = zone
		combo_streak[player] = 1

	var n := combo_streak[player]
	if n >= 2:
		var combo_pts: int = COMBO_MULTIPLIERS[zone] * n
		points += combo_pts
		combo_scored.emit(player, zone, n, combo_pts)

	# Track zone points before Full Star check
	zone_points_scored[zone][player] += points

	# Full Star check
	var all_mine := true
	for s in range(SLOTS_PER_PLATE):
		if plate_slots[zone][s] != player:
			all_mine = false
			break

	if all_mine:
		# Double: add the total zone points again as bonus
		var bonus: int = zone_points_scored[zone][player]
		points += bonus
		full_star_achieved.emit(player, zone, bonus)

	scores[player] += points
	score_updated.emit(player, scores[player])

	# Sudden death check
	if is_overtime and points > 0:
		end_match()

	return points


func remove_ball_from_plate(zone: int, slot: int) -> void:
	## Called when a ball is knocked out of a plate
	plate_slots[zone][slot] = -1


func find_empty_slot(zone: int) -> int:
	for i in range(SLOTS_PER_PLATE):
		if plate_slots[zone][i] == -1:
			return i
	return -1


func calculate_zone_points(zone: int, player: int) -> int:
	## Calculate total base points a player has in a zone
	var count := 0
	for s in range(SLOTS_PER_PLATE):
		if plate_slots[zone][s] == player:
			count += 1
	return count * BASE_POINTS[zone]


func get_player_color(player: int) -> Color:
	if player == 0:
		return Color(0.9, 0.2, 0.2)  # Red
	else:
		return Color(0.2, 0.4, 0.9)  # Blue


func get_player_name(player: int) -> String:
	if player == 0:
		return "Red"
	else:
		return "Blue"
