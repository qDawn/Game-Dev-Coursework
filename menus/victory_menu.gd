extends Node2D

func _ready() -> void:
	$Panel/score_label.text = "Final score: %s" % PlayerInfo.last_score
	$Panel/kills_label.text = "Enemies defeated: %s" % PlayerInfo.last_kills
	$Panel/time_label.text = "Time taken: %s" % PlayerInfo.last_time_taken
	
	if PlayerInfo.current_level < 20: $next_level_button.text = "Start level %s" % PlayerInfo.current_level
	else: $next_level_button.visible = false

func _on_next_level_button_pressed() -> void:
	PlayerInfo.current_level = PlayerInfo.last_level + 1
	get_tree().change_scene_to_file("res://game.tscn")

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func _on_restart_button_pressed() -> void:
	PlayerInfo.current_level = PlayerInfo.last_level
	get_tree().change_scene_to_file("res://game.tscn")
