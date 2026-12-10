extends Node2D

func _ready() -> void:
	#difficulty loading
	$difficulty_button.select(difficulty_to_index(PlayerInfo.difficulty))
	
	$Panel/final_score_label.text = "Final score: %s" % PlayerInfo.last_final_score
	$Panel/score_label.text = "Score: %s" % PlayerInfo.last_score
	$Panel/kills_label.text = "Enemies defeated: %s" % PlayerInfo.last_kills
	$Panel/possessions_label.text = "Enemies possessed: %s" % PlayerInfo.last_possessions
	$Panel/time_label.text = "Time taken: %s" % PlayerInfo.last_time_taken
	
	if PlayerInfo.current_level <= 21: $next_level_button.text = "Next level"
	else: 
		$next_level_button.visible = false
		$difficulty_button.visible = false
	

func _on_next_level_button_pressed() -> void:
	PlayerInfo.current_level = PlayerInfo.last_level + 1
	get_tree().change_scene_to_file("res://game.tscn")

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func _on_restart_button_pressed() -> void:
	PlayerInfo.current_level = PlayerInfo.last_level
	get_tree().change_scene_to_file("res://game.tscn")

func _on_difficulty_button_item_selected(index: int) -> void:
	match index:
		0: PlayerInfo.difficulty = 0.75 # easy
		1: PlayerInfo.difficulty = 1.0 # normal
		2: PlayerInfo.difficulty = 1.25 # hard
		
func difficulty_to_index(difficulty : float) -> int:
	match difficulty:
		0.75: return 0
		1.0: return 1
		1.25: return 2
	return -1
