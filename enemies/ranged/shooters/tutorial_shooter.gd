extends "res://enemies/ranged/shooters/basic_shooter.gd"

func _ready() -> void:
	super()
	max_health = 25
	current_health = 25
	#how fast it moves
	speed = base_speed
	#how close it gets to the player
	min_range = 200
	#how far it attacks from
	attack_range = 300
	#how fast it can attack
	attack_cooldown = base_attack_cooldown
	#how fast its projectiles move
	bullet_speed = 200
	#damage
	damage = 6
	#how long the ability lasts
	ability_duration = 2
	default_bullet = load("res://projectiles/basic_bullet_salt.tscn")
	used_ability = true

func _on_take_damage(num: float) -> void:
	super(num)
	if state == 'dead':
		$'..'.emit_signal("enemy_died")

func _on_possession_window_timeout() -> void:
	$'..'.emit_signal("failed_possession")
	super()
