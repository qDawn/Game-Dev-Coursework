extends "res://enemies/superclasses/enemy_shooter.gd"

func _ready() -> void:
	super()
	max_health = 5
	current_health = 5
	speed = 80
	min_range = 200
	attack_range = 400
	damage = 5
	attack_cooldown = 1.2
	bullet_speed = 200
	default_bullet = load("res://projectiles/basic_bullet_spirit.tscn")

func _on_attack(_direction: Vector2) -> bool:
	if not super(_direction): return false
	fire_bullet(_direction,bullet_speed,damage,default_bullet)
	return true
