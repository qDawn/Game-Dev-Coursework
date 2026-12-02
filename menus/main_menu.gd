extends Control


func _ready() -> void:
	Highscores.load_high_scores()
	var highscore_str: String = "Top highscores\n"
	for highscore in Highscores.high_scores:
		highscore_str += "%s\n" % highscore
	$highscores_label.text = highscore_str
	%difficulty_button.select(difficulty_to_index(PlayerInfo.difficulty))
	$story_button/Label.text = "Story- %s" % PlayerInfo.level
	
	if PlayerInfo.level < 1:
		$endless_button.hide()
		$compendium_button.hide()
		%difficulty_button.hide()

func _on_difficulty_button_item_selected(index: int) -> void:
	match index:
		0:
			PlayerInfo.difficulty = 0.75 # easy
		1:
			PlayerInfo.difficulty = 1.0 # normal
		2:
			PlayerInfo.difficulty = 1.25 # hard
	PlayerInfo.difficulty_scale()

func difficulty_to_index(difficulty : float) -> int:
	match difficulty:
		0.75:
			return 0
		1.0:
			return 1
		1.25:
			return 2
	return -1

func _on_settings_button_pressed() -> void:
	pass # Replace with function body.

func _on_story_button_pressed() -> void:
	if PlayerInfo.level == 0:
		get_tree().change_scene_to_file("res://tutorial.tscn")
	

func _on_endless_button_pressed() -> void:
	PlayerInfo.start_new_run()
	Options.load_options()
	get_tree().change_scene_to_file("res://game.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()
	
func _on_compendium_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/compendium_stage.tscn")

func _on_credits_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/credit_menu.tscn")
