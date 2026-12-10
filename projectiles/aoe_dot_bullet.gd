extends "res://projectiles/basic_bullet.gd"

const AOE_DOT = preload("uid://dyfqojoljvqhi")
var size = 1.0
var dot_damage = 0.5

func _ready() -> void:
	expiry_time = 0.5
	super()
	

func _on_expiry_timer_timeout() -> void:
	if is_inside_tree():
		#Spawns an area that attacks enemies and heals allies
		var area: Area2D = AOE_DOT.instantiate()
		area.scale *= size
		area.global_position = global_position
		area.attacking_group = attacking_group
		area.damage = dot_damage
		get_tree().current_scene.call_deferred("add_child",area)
		
		#Play custom sound
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = &"sfx"
		player.stream = load("res://assets/sounds/sfx/shatter.ogg")
		player.finished.connect(player.queue_free)
		get_tree().current_scene.add_child(player)
		player.play()
	super()
