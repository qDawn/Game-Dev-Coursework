extends "res://game.gd"

signal player_moved
signal player_attacked
signal player_ability
signal enemy_died
signal unpossessable_died
signal possession
signal failed_possession
signal cancel_possession

var progression_level: int = 0
var progression: float = 0

var progression_hints: Array[Dictionary] = [{"hint": "Welcome back! Try moving around with WASD!", "step": 0},
										{"hint": "Try attacking by aiming the mouse and left clicking!", "step": 1},
										{"hint": "Try pressing the space bar to use your ability!", "step": 2},
										{"hint": "You see that circle with the exclamation mark?", "continuous": true, "fill_scale": 30},
										{"hint": "Make sure to keep your distance!", "continuous": true, "fill_scale": 30},
										{"hint": "A big scary enemy might just arrive at the spot!", "continuous": true, "fill_scale": 30},
										{"hint": "Are you ready?", "continuous": true, "fill_scale": 30},
										{"hint": "Using what you've learnt, try to defeat the enemy!", "step": 3},
										{"hint": "The enemy is now 'downed'! Try move close, then RIGHT CLICK to possess!", "step": 4},
										{"hint": "While possessing an enemy, you can use its weapon and abilities!", "continuous": true, "fill_scale": 20},
										{"hint": "Just be wary of its purple health bar at the top left below yours.", "continuous": true, "fill_scale": 20},
										{"hint": "Nothing lasts forever!", "continuous": true, "fill_scale": 30},
										{"hint": "Give your new body a spin by attacking (Left clicking) and using its ability (Spacebar)!", "step": 5},
										{"hint": "Now, while possessing an enemy, try pressing Q to 'dismount'!", "step": 6},
										{"hint": "Dismounting from a body will instantly reset your ability's cooldown!", "continuous": true, "fill_scale": 20},
										{"hint": "So, if you ever find yourself cornered with a weak body, you can always ditch it and run!", "continuous": true, "fill_scale": 20},
										{"hint": "Now, unfortunately, you won't be able to possess all enemies...", "continuous": true, "fill_scale": 20},
										{"hint": "Certain enemies just have a protection too strong! (even I can't do anything about it!)", "continuous": true, "fill_scale": 20},
										{"hint": "You can quickly tell if an enemy can't be possessed if they have a certain aura.", "continuous": true, "fill_scale": 20},
										{"hint": "Try take an unpossessable enemy down!", "step": 7},
										{"hint": "With that being said, if your red health bar at the top goes empty, you will die. (again).", "continuous": true, "fill_scale": 20},
										{"hint": "If the purple health bar of the body you're possessing goes empty, you won't die!", "continuous": true, "fill_scale": 20},
										{"hint": "Though, it does break you out of a possession, which forces your ability into cooldown! (oh no!)", "continuous": true, "fill_scale": 20},
										{"hint": "So, if your ride is breaking down, it might be a good idea to ditch it.", "continuous": true, "fill_scale": 20},
										{"hint": "If you ever need a break, you can press Esc to pause!", "continuous": true, "fill_scale": 20},
										{"hint": "You're doing pretty well for someone who just got transmigrated to another world!", "continuous": true, "fill_scale": 20},
										{"hint": "But one last thing. Sometimes after you defeat the enemy, it will leave it's soul behind.", "continuous": true, "fill_scale": 20},
										{"hint": "When you are on low health, you can go close to it and devour the soul to heal you.", "continuous": true, "fill_scale": 20},
										{"hint": "But to absorb the soul of enemies, you must be in your original form!", "continuous": true, "fill_scale": 20},
										{"hint": "Enough talking, it's now time to put it all to the test!", "continuous": true, "fill_scale": 20, "wave_spawn_flag": true},
										{"hint": "I hope you're ready, protagonist from another world!", "continuous": true, "fill_scale": 20},
										{"hint": "Try and take all the enemies down!", "step": 9},
										{"hint": "There might be hope for this world after all...", "continuous": true, "fill_scale": 20},
										{"hint": "Feel free to continue practicing here for as long as you need!", "continuous": true, "fill_scale": 20, "free_mode_buttons_flag": true},
										{"hint": "We have all the time in the world."},
										]
var current_hint: Dictionary

const TUTORIAL_SHOOTER = preload("uid://c0yku3jiwi1nw")
const ENEMY_SPAWNER = preload("uid://dnsjvyo45hrvf")

func _ready() -> void:
	_on_next_action_timer_timeout()
	connect("player_moved", _on_player_moved)
	connect("player_attacked", _on_player_attack)
	connect("player_ability", _on_player_ability)
	connect("enemy_died", _on_enemy_died)
	connect("unpossessable_died", _on_unpossessable_died)
	connect("possession", _on_possession)
	connect("failed_possession", _on_failed_possession)
	connect("cancel_possession", _on_cancel_possession)


func _process(delta: float) -> void:
	if not $next_action_timer.is_stopped(): return
	#If the hint is continuous, it is shown until it is filled
	if current_hint.has("continuous"): 
		progression += current_hint.get("fill_scale", 30) * delta

	if %ui.get_progress() == 1: transition_to_next_progression()
	%ui.emit_signal("progression_change", progression)

func _on_next_action_timer_timeout() -> void:
	#Show the next hint if it exists
	if progression_level < progression_hints.size():
		current_hint = progression_hints[progression_level]
		%ui.emit_signal("hint_change", current_hint.get("hint"))
		if current_hint.get("step") in [3,7,9]:
			#Spawn enemies 
			if get_tree().get_nodes_in_group("enemy_spawner"):
				activate_spawners()
			else:
				spawn_enemy()
		
		if current_hint.get("wave_spawn_flag"): for i in range(2): spawn_spawner()
		
		if current_hint.get("free_mode_buttons_flag"): $'%ui/free_mode_buttons'.visible = true
		if current_hint.get("continuous"): $'%ui/skip_button'.visible = true
		else: $'%ui/skip_button'.visible = false

func transition_to_next_progression():
	if current_hint.get("step") in [2,6]:
		spawn_spawner()
	elif current_hint.get("step") == 9:
		if PlayerInfo.highest_level == 0:
			PlayerInfo.increment_level()
		
	progression = 0
	progression_level += 1
	if not current_hint.has("continuous"): 
		%ui.emit_signal("hint_change", "Nice work!")
		$next_action_timer.start()
	else:
		_on_next_action_timer_timeout()

#method for spawning spawners
func spawn_spawner() -> void:
	var spawner: EnemySpawner = ENEMY_SPAWNER.instantiate()
	spawner.global_position = Vector2(randf_range(-512,512),randf_range(-320,320))
	spawner.enemy = TUTORIAL_SHOOTER
	if current_hint.get("step") == 6: spawner.possessable = false
	get_tree().current_scene.add_child(spawner)

#method for spawning enemies
func spawn_enemy() -> void:
	if get_tree().get_nodes_in_group("enemy").size() >= 4: return
	
	var e: Enemy = TUTORIAL_SHOOTER.instantiate()
	e.global_position = Vector2(randf_range(-512,512),randf_range(-320,320))
	get_tree().current_scene.add_child(e)

func _on_player_moved(delta: float):
	if current_hint.get("step") == 0 and $next_action_timer.is_stopped():
		progression += 50*delta

func _on_player_attack():
	if $next_action_timer.is_stopped():
		if current_hint.get("step") == 1:
			progression += 20
		elif current_hint.get("step") == 5 and %Player.possession_target:
			progression += 20
		
func _on_player_ability():
	if $next_action_timer.is_stopped():
		if current_hint.get("step") == 2:
			progression += 33.5
		elif current_hint.get("step") == 5 and %Player.possession_target:
			progression += 20

func _on_enemy_died():
	if current_hint.get("step") == 3 and $next_action_timer.is_stopped():
		progression = 100
	elif current_hint.get("step") == 9:
		if progression == 0:
			for i in range(2): spawn_spawner()
		elif progression == 25:
			activate_spawners()
		progression += 25
		
func _on_unpossessable_died():
	if current_hint.get("step") == 7: progression = 100

func _on_possession():
	if current_hint.get("step") in [3,4]:
		progression = 100

func _on_failed_possession():
	if current_hint.get("step") == 4:
		progression_level = 7
		progression = 0
		%ui.emit_signal("hint_change", "Uh oh! You didn't possess in time!")
		$next_action_timer.start()

func _on_cancel_possession():
	if current_hint.get("step") == 6:
		progression = 100

func activate_spawners() -> void:
	for spawner: EnemySpawner in get_tree().get_nodes_in_group("enemy_spawner"):
		spawner.emit_signal("spawn")

func skip_hint() -> void:
	if current_hint.get("continuous"):
		progression = 100

func _on_skip_tutorial_button_pressed() -> void:
	if PlayerInfo.highest_level == 0: PlayerInfo.increment_level()
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")
