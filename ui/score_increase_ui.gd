extends Label

func _ready() -> void:
	self_modulate = Color.GOLD
	
	var fade_tween: Tween = create_tween()
	fade_tween.set_parallel(true)
	fade_tween.tween_property($".","self_modulate:a",0,0.5)
	fade_tween.tween_property($".","position:y",position.y-30,0.5)
	fade_tween.set_parallel(false)
	fade_tween.tween_callback(queue_free)
	
func _on_expiry_timer_timeout() -> void:
	queue_free()
