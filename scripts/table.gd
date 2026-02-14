extends Node2D

## The main table node - draws the playing surface visually.

const TABLE_COLOR := Color(0.15, 0.45, 0.15)  # Green felt
const RAIL_COLOR := Color(0.35, 0.2, 0.1)  # Wood brown
const LINE_COLOR := Color(1.0, 1.0, 1.0, 0.5)
const STAR_COLORS := [
	Color(1.0, 0.85, 0.0, 0.3),  # Gold for Star #1
	Color(0.7, 0.7, 0.9, 0.3),   # Silver for Star #2
	Color(0.8, 0.5, 0.2, 0.3),   # Bronze for Star #3
]

const TABLE_LEFT := 40.0
const TABLE_RIGHT := 680.0
const TABLE_TOP := 60.0
const TABLE_BOTTOM := 1220.0
const RAIL_WIDTH := 12.0
const SERVE_LINE_Y := 1100.0

# Star plate positions (center Y)
const STAR_POSITIONS_Y := [200.0, 440.0, 700.0]
const STAR_CENTER_X := 360.0


func _draw() -> void:
	# Table surface
	var table_rect := Rect2(TABLE_LEFT, TABLE_TOP, TABLE_RIGHT - TABLE_LEFT, TABLE_BOTTOM - TABLE_TOP)
	draw_rect(table_rect, TABLE_COLOR)

	# Rails (borders)
	# Top
	draw_rect(Rect2(TABLE_LEFT - RAIL_WIDTH, TABLE_TOP - RAIL_WIDTH,
		TABLE_RIGHT - TABLE_LEFT + RAIL_WIDTH * 2, RAIL_WIDTH), RAIL_COLOR)
	# Bottom
	draw_rect(Rect2(TABLE_LEFT - RAIL_WIDTH, TABLE_BOTTOM,
		TABLE_RIGHT - TABLE_LEFT + RAIL_WIDTH * 2, RAIL_WIDTH), RAIL_COLOR)
	# Left
	draw_rect(Rect2(TABLE_LEFT - RAIL_WIDTH, TABLE_TOP - RAIL_WIDTH,
		RAIL_WIDTH, TABLE_BOTTOM - TABLE_TOP + RAIL_WIDTH * 2), RAIL_COLOR)
	# Right
	draw_rect(Rect2(TABLE_RIGHT, TABLE_TOP - RAIL_WIDTH,
		RAIL_WIDTH, TABLE_BOTTOM - TABLE_TOP + RAIL_WIDTH * 2), RAIL_COLOR)

	# Serve line
	draw_dashed_line(
		Vector2(TABLE_LEFT + 10, SERVE_LINE_Y),
		Vector2(TABLE_RIGHT - 10, SERVE_LINE_Y),
		LINE_COLOR, 2.0, 8.0)

	# Serve line label
	draw_string(ThemeDB.fallback_font, Vector2(TABLE_LEFT + 10, SERVE_LINE_Y + 20),
		"SERVE LINE", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, LINE_COLOR)

	# Star plate zones (circles)
	for i in range(3):
		draw_circle(Vector2(STAR_CENTER_X, STAR_POSITIONS_Y[i]), 80.0, STAR_COLORS[i])
		draw_arc(Vector2(STAR_CENTER_X, STAR_POSITIONS_Y[i]), 80.0, 0, TAU, 64,
			Color(1, 1, 1, 0.4), 2.0)

	# Incline indicator (subtle gradient suggestion)
	# Arrows pointing down to suggest incline
	for y in range(3):
		var arrow_y: float = 900.0 + y * 60.0
		var arrow_color := Color(1, 1, 1, 0.15)
		draw_line(Vector2(STAR_CENTER_X - 8, arrow_y), Vector2(STAR_CENTER_X, arrow_y + 12), arrow_color, 2.0)
		draw_line(Vector2(STAR_CENTER_X + 8, arrow_y), Vector2(STAR_CENTER_X, arrow_y + 12), arrow_color, 2.0)
