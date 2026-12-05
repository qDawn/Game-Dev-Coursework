extends CanvasLayer

const CONTROLS_MENU = preload("uid://ddgm7b33h2whq")
const VISUALS_MENU = preload("uid://kxrvwgq308ln")
const AUDIO_MENU = preload("uid://b177hwfg5q70")


func _on_return_pressed() -> void:
	Options.save_options()
	get_parent().get_node("PauseMenu").show()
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
