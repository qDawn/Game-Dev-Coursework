extends Area2D

var attacking_group: String
var damage: float = 0.5


func _ready() -> void:
	# Changes size of cross particle spawn area to match aoe dot area
	if $CollisionShape2D.shape is CircleShape2D:
		$CrossAreaParticle.set_sphere_radius($CollisionShape2D.shape.radius)
		
	if Options.particle_toggled("Holy"):
		$CrossAreaParticle.emitting = true
		
func _on_expiry_timer_timeout() -> void:
	queue_free()


func _on_damage_timer_timeout() -> void: 
	for body: Node2D in get_overlapping_bodies():
		#Effects cannot be applied to player
		if body.is_in_group("player"): continue
		#Enemies take damage and receive slow effect
		if body.is_in_group(attacking_group): 
			body.emit_signal("take_damage",damage)
			body.emit_signal("take_effect","slow",1)
		#Heals allies
		elif not body.is_in_group("ally"): 
			if body.has_signal("heal"):
				body.emit_signal("heal",damage)
