extends Node2D

var progression_level: int = 1
var progression: float = 0

func _ready() -> void:
	$Camera2D/tutorial_ui.emit_signal("hint_change", "Try moving around with WASD!")
	connect()
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not $next_action_timer.is_stopped(): return
	if progression_level == 1:
		if PlayerInfo.get_player_direction().length() != 0: progression += 50*delta

	elif progression_level == 2:
		if Input.is_action_just_pressed("shoot"):
			progression += 0.1
		
	if $Camera2D/tutorial_ui.get_progress() == 1:
		transition_to_next_progression()
	$Camera2D/tutorial_ui.emit_signal("progression_change", progression)

func _on_next_action_timer_timeout() -> void:
	pass # Replace with function body.

func transition_to_next_progression():
	progression_level += 1
	progression = 0
	$Camera2D/tutorial_ui.emit_signal("hint_change", "Nice work!")
	$next_action_timer.start()
