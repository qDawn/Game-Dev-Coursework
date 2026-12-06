extends CanvasLayer

const CONTROLS_MENU = preload("uid://ddgm7b33h2whq")
const VISUALS_MENU = preload("uid://kxrvwgq308ln")
const AUDIO_MENU = preload("uid://b177hwfg5q70")


func _on_return_pressed() -> void:
	Options.save_options()
	#If accessed from pause menu then go back to pause menu. If not return to main menu
	if get_parent().has_node("PauseMenu"):
		get_parent().get_node("PauseMenu").show()
	else:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://menus/main_menu.tscn")
		
	queue_free()
	
func _on_visuals_pressed() -> void:
	var visuals = VISUALS_MENU.instantiate()
	get_parent().add_child(visuals)
	visible = false

func _on_controls_pressed() -> void:
	var controls = CONTROLS_MENU.instantiate()
	get_parent().add_child(controls)
	visible = false

func _on_audio_pressed() -> void:
	var controls = AUDIO_MENU.instantiate()
	get_parent().add_child(controls)
	visible = false
