extends Node2D

signal setup
var laser_width: float = 10
var damage: float = 1
var target_group: String = "ally"

func _ready() -> void:
	connect("setup",_on_setup)

func _on_expiration_timer_timeout() -> void:
	#Sends damage signal to all target group entities colliding with the laser
	for body in $collision_box.get_overlapping_bodies():
		if body.is_in_group(target_group):
			body.emit_signal("take_damage", damage)
	
	#Plays laser sound
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = &"sfx"
	player.stream = load("res://assets/sounds/sfx/laser_sfx.ogg")
	player.finished.connect(player.queue_free)
	get_tree().current_scene.add_child(player)
	player.play()
	queue_free()

func _on_prime_timer_timeout() -> void:
	$Line2D.width = laser_width
	$expiration_timer.start()
	
#Creates a line representing the laser and a collisionshape for the laser
func _on_setup(prime_time: float, start_point: Vector2, end_point: Vector2, width: float) -> void:
	$prime_timer.start(prime_time)
	$Line2D.add_point(start_point)
	$Line2D.add_point(end_point)
	$collision_box/CollisionShape2D.shape = $collision_box/CollisionShape2D.shape.duplicate()
	$collision_box/CollisionShape2D.shape.a = start_point
	$collision_box/CollisionShape2D.shape.b = end_point
	width = width
