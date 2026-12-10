extends Area2D

var damage : int = 10
var attack_group : String

func _ready() -> void:
	$chargeup_sfx.play()
	$CrossAreaParticle.set_sphere_radius($CollisionShape2D.shape.radius)
	$CrossAreaParticle.amount = floor($CollisionShape2D.shape.radius / 5)

func _process(_delta: float) -> void:
	$Sprite2D.self_modulate = Color(1,1,1,($timer.wait_time-$timer.time_left)/$timer.wait_time)

func _on_timer_timeout() -> void:
	#Sends damage signal to all target group entities colliding with the smite
	for body in get_overlapping_bodies():
		if body.is_in_group(attack_group):
			body.emit_signal('take_damage', damage)
			
	#Plays smite explosion soundw
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = &"sfx"
	player.stream = load("res://assets/sounds/sfx/smite_explosion.ogg")
	player.finished.connect(player.queue_free)
	get_tree().current_scene.add_child(player)
	player.play()
	queue_free()
