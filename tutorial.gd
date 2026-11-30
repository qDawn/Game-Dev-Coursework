extends Node2D

signal player_attacked
signal player_ability

var progression_level: int = 1
var progression: float = 0

func _ready() -> void:
	$Camera2D/tutorial_ui.emit_signal("hint_change", "Try moving around with WASD!")
	connect("player_attacked", _on_player_attack)
	connect("player_ability", _on_player_ability)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not $next_action_timer.is_stopped(): return
	if progression_level == 1:
		if PlayerInfo.get_player_direction().length() != 0: progression += 50*delta

	if $Camera2D/tutorial_ui.get_progress() == 1:
		transition_to_next_progression()
	$Camera2D/tutorial_ui.emit_signal("progression_change", progression)

func _on_next_action_timer_timeout() -> void:
	if progression_level == 2:
		$Camera2D/tutorial_ui.emit_signal("hint_change", "Try attacking by aiming the mouse and left clicking!")
	elif progression_level == 3:
		$Camera2D/tutorial_ui.emit_signal("hint_change", "Try pressing the space bar to use your ability!")

func transition_to_next_progression():
	progression_level += 1
	progression = 0
	$Camera2D/tutorial_ui.emit_signal("hint_change", "Nice work!")
	$next_action_timer.start()
	
func _on_player_attack():
	if progression_level == 2 and $next_action_timer.is_stopped():
		progression += 20
		
func _on_player_ability():
	if progression_level == 3 and $next_action_timer.is_stopped():
		progression += 33.5
