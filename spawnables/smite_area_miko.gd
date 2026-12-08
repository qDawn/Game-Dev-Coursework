extends "res://spawnables/smite_area.gd"


func _ready() -> void:
	super()
	$PaperDollParticle.set_sphere_radius($CollisionShape2D.shape.radius)

func _on_timer_timeout() -> void:
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = &"sfx"
	player.stream = load("res://assets/sounds/sfx/smite_explosion.ogg")
	player.finished.connect(player.queue_free)
	get_tree().current_scene.add_child(player)
	player.play()
	super()
