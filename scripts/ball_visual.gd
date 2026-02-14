extends Node2D

## Draws the ball visually using _draw() instead of a sprite.

var ball_color: Color = Color.RED
var radius: float = 18.0


func _draw() -> void:
	# Main ball
	draw_circle(Vector2.ZERO, radius, ball_color)
	# Highlight (sheen)
	var highlight := Color(1, 1, 1, 0.35)
	draw_circle(Vector2(-4, -4), radius * 0.4, highlight)
	# Outline
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, ball_color.darkened(0.3), 1.5)
