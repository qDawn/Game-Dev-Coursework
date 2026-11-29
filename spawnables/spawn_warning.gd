extends Node2D

var radius: float = 60
var duration: float = 2.5
var color: Color = Color(1.0, 0.15, 0.15)

var age: float = 0

func _ready() -> void:
	z_index = 5

func _process(delta: float) -> void:
	age += delta
	queue_redraw()
	if age >= duration + 0.3: queue_free()

func _draw() -> void:
	var progress: float = clampf(age / duration, 0.0, 1.0)
	if age >= duration:
		var fade: float = 1.0 - (age - duration) / 0.3
		draw_circle(Vector2.ZERO, radius * 1.3, Color(1, 1, 1, 0.6 * fade))
		return
	var pulse: float = 0.5 + 0.5 * sin(age * (6.0 + 14.0 * progress))
	draw_circle(Vector2.ZERO, radius, Color(color, 0.08 + 0.25 * pulse))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 48, Color(color, 0.95), 3.0)
	draw_arc(Vector2.ZERO, radius * (2.0 - progress), 0, TAU, 48, Color(color, 0.6), 2.0)
	draw_line(Vector2(0, -radius * 0.45), Vector2(0, radius * 0.1), Color(1, 1, 1, 0.5 + 0.5 * pulse), 5.0)
	draw_circle(Vector2(0, radius * 0.32), 4.0, Color(1, 1, 1, 0.5 + 0.5 * pulse))
