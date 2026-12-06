extends BasicBullet
const SALT_BREAK_PARTICLE = preload("uid://cvqrqrhonq8er")

func _on_expiry_timer_timeout() -> void:
	if Options.particle_toggled("Explosion"):
		var p : GPUParticles2D = SALT_BREAK_PARTICLE.instantiate()
		p.global_position = global_position
		p.restart()
		get_tree().current_scene.add_child(p)
	super()
