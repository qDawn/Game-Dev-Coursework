extends "res://menus/pause_menu.gd"

func _on_resume_pressed() -> void:
	super()
	$'..'.emit_signal("unpaused")
	
func _on_skip_tutorial_button_pressed() -> void:
	if PlayerInfo.highest_level == 0: PlayerInfo.increment_level()
	_on_resume_pressed()
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")
