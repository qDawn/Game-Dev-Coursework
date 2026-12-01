extends Node2D

signal player_moved
signal player_attacked
signal player_ability
signal enemy_died
signal possession
signal failed_possession
signal cancel_possession
signal unpaused

var progression_level: int = 10
var progression: float = 0

var progression_hints: Array[Dictionary] = [{"hint": "Try moving around with WASD!"},
										{"hint": "Try attacking by aiming the mouse and left clicking!"},
										{"hint": "Try pressing the space bar to use your ability!"},
										{"hint": "Using what you've learnt, try to defeat the enemy!"},
										{"hint": "The enemy is now 'downed'! Try move close, then RIGHT CLICK to possess!"},
										{"hint": "While possessing an enemy, you can use its weapon and abilities!", "continuous": true, "fill_scale": 20},
										{"hint": "Just be wary of its purple health bar at the top left below yours.", "continuous": true, "fill_scale": 20},
										{"hint": "Nothing lasts forever!", "continuous": true, "fill_scale": 30},
										{"hint": "Now, while possessing an enemy, try pressing Q to 'dismount'!"},
										{"hint": "So that's about it!", "continuous": true, "fill_scale": 30},
<<<<<<< HEAD
										{"hint": "If you ever need a break, you can press Esc to pause!"},
=======
										{"hint": "If you press Esc, you can pause the game and go back to the main menu!", "continuous": true, "fill_scale": 20},
										{"hint": "Feel free to continue training here, though."},
>>>>>>> 46378bf1a434ac162b519a455de6085732acd18c
										]
var current_hint: Dictionary

const TUTORIAL_SHOOTER = preload("uid://c0yku3jiwi1nw")

func _ready() -> void:
	current_hint = progression_hints[progression_level]
	
	$cam/ui.emit_signal("hint_change", current_hint.get("hint"))
	_on_next_action_timer_timeout()
	connect("player_moved", _on_player_moved)
	connect("player_attacked", _on_player_attack)
	connect("player_ability", _on_player_ability)
	connect("enemy_died", _on_enemy_died)
	connect("possession", _on_possession)
	connect("failed_possession", _on_failed_possession)
	connect("cancel_possession", _on_cancel_possession)
	connect("unpaused", _on_unpaused)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if progression_level >= 3 and not get_tree().get_nodes_in_group("enemy") and not PlayerInfo.possession_target: 
		spawn_enemy(TUTORIAL_SHOOTER)
	
	if not $next_action_timer.is_stopped(): return
	if current_hint.has("continuous"): 
		progression += current_hint.get("fill_scale", 30) * delta

	if $cam/ui.get_progress() == 1: transition_to_next_progression()
	$cam/ui.emit_signal("progression_change", progression)

func _on_next_action_timer_timeout() -> void:
	if progression_level < progression_hints.size():
		current_hint = progression_hints[progression_level]
		$cam/ui.emit_signal("hint_change", current_hint.get("hint"))

		

func transition_to_next_progression():
	progression = 0
	progression_level += 1
	if progression_level < progression_hints.size():
		if not current_hint.has("continuous"): 
			$cam/ui.emit_signal("hint_change", "Nice work!")
			$next_action_timer.start()
		else:
			_on_next_action_timer_timeout()


#method for spawning enemies
func spawn_enemy(enemy_resource : Resource) -> void:
	var enemy: Enemy = enemy_resource.instantiate()
	enemy.global_position = Vector2(randf_range(-512,512),randf_range(-256,256))
	add_child(enemy)

func _on_player_moved(delta: float):
	if progression_level == 0 and $next_action_timer.is_stopped():
		progression += 50*delta

func _on_player_attack():
	if progression_level == 1 and $next_action_timer.is_stopped():
		progression += 20
		
func _on_player_ability():
	if progression_level == 2 and $next_action_timer.is_stopped():
		progression += 33.5
		
func _on_enemy_died():
	if progression_level == 3 and $next_action_timer.is_stopped():
		progression = 100

func _on_possession():
	if progression_level == 4:
		progression = 100

func _on_failed_possession():
	if progression_level == 4:
		progression_level = 3
		progression = 0
		$cam/ui.emit_signal("hint_change", "Uh oh! You didn't possess in time!")
		$next_action_timer.start()

func _on_cancel_possession():
	if progression_level == 8:
		progression = 100

func _on_unpaused():
	if progression_level == 10:
		progression = 100
