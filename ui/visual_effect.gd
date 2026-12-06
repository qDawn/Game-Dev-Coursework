extends Sprite2D

class_name VisualEffect

var expiry_time: float = 0.5

func _ready() -> void:
	$expiry_time.start(expiry_time)
	
func _on_expiry_time_timeout() -> void:
	queue_free()
