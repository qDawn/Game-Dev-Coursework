extends "res://ui/ui.gd"

signal progression_change
signal hint_change


func _ready() -> void:
	super()
	connect("progression_change",_on_progression_change)
	connect("hint_change", _on_hint_change)
	
func _on_progression_change(new_progression):
	$progress.value = new_progression

func _on_hint_change(new_text: String):
	$hint.text = new_text
	
func get_progress() -> float:
	return $progress.value / $progress.max_value
