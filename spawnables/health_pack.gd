extends Area2D

#Heals the player by heal amount
var heal : float 

func _ready() -> void:
	$ProgressBar.max_value = $ExpiryTimer.wait_time
	$ProgressBar.value = $ExpiryTimer.wait_time
	pass

func _process(_delta :float ) -> void:
	$ProgressBar.value = $ExpiryTimer.time_left

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.max_health == body.current_health: return
		body.emit_signal("heal", heal)
		
		#instantly makes it invisble. Looks like its gone even if its waiting to be freed
		visible = false
		queue_free()

func _on_expiry_timer_timeout() -> void:
	queue_free()
