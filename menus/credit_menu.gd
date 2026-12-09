extends CanvasLayer

func _on_return_pressed() -> void:
	get_tree().paused = false
	get_parent().get_node("MainMenu").show()
	queue_free()
