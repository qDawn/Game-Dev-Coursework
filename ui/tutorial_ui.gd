extends "res://ui/ui.gd"

signal progression_change
signal hint_change


func _ready() -> void:
	super()
	connect("progression_change",_on_progression_change)
	connect("hint_change", _on_hint_change)
	
func _process(_delta: float) -> void:
	#possession health ui
	if %Player.possession_target:
		$possession_health_bar.visible = true
		on_possession_health_changed()
	else: $possession_health_bar.visible = false
		
	#ability ui
	if not %Player.possession_target: on_ability_changed(%Player.get_ability_cooldown())
	else: on_ability_changed(%Player.possession_target.get_ability_cooldown())
	
	#attack ui
	if not %Player.possession_target: on_attack_changed(%Player.get_attack_cooldown())
	else: on_attack_changed(%Player.possession_target.get_attack_cooldown())
		

	
func _on_progression_change(new_progression):
	$progress.value = new_progression

func _on_hint_change(new_text: String):
	$hint.text = new_text
	
func get_progress() -> float:
	return $progress.value / $progress.max_value

func _on_spawn_enemy_button_pressed() -> void:
	get_tree().current_scene.spawn_enemy()

func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func _on_skip_button_pressed() -> void:
	get_tree().current_scene.skip_hint()
	
func on_score_changed() -> void:
	pass
