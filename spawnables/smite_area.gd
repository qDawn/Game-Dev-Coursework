extends Area2D

var damage : int = 10
var attack_group : String

func _ready() -> void:
	$chargeup_sfx.play()
	$CrossAreaParticle.set_sphere_radius($CollisionShape2D.shape.radius)

func _process(_delta: float) -> void:
	$Sprite2D.self_modulate = Color(1,1,1,($timer.wait_time-$timer.time_left)/$timer.wait_time)

func _on_timer_timeout() -> void:
	for body in get_overlapping_bodies():
		if body.is_in_group(attack_group):
			body.emit_signal('take_damage', damage)

	queue_free()
