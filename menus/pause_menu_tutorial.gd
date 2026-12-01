extends "res://menus/pause_menu.gd"

func _on_resume_pressed() -> void:
	super()
	$'..'.emit_signal("unpaused")
