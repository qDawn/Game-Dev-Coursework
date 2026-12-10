extends Area2D

const EXPLOSION_PARTICLE = preload("uid://r8tbki02yhy")
#Heals the player by heal amount
var heal : float 

func _ready() -> void:
	$ProgressBar.max_value = $ExpiryTimer.wait_time
	$ProgressBar.value = $ExpiryTimer.wait_time
	pass

func _process(_delta :float ) -> void:
	$ProgressBar.value = $ExpiryTimer.time_left

func _on_body_entered(body: Node2D) -> void:
	#Only heals the player if the player is not at max health and is currently not posessing
	if body.is_in_group("player"):
		body.emit_signal("heal", heal)
		
		#instantly makes it invisble. Looks like its gone even if its waiting to be freed
		visible = false
		#spawn_particle()
		
		#Plays smite explosion sound
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = &"sfx"
		player.stream = load("res://assets/sounds/sfx/heal.ogg")
		player.finished.connect(player.queue_free)
		get_tree().current_scene.add_child(player)
		player.play()

		queue_free()

func _on_expiry_timer_timeout() -> void:
	queue_free()

func spawn_particle() -> void:
	var p = EXPLOSION_PARTICLE.instantiate()
	p.global_position = global_position
	p.restart()
	get_tree().current_scene.add_child(p)
