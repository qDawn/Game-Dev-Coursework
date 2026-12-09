extends "res://enemies/superclasses/enemy_shooter.gd"

var boost: float = 1

func _ready() -> void:
	max_health = 5*boost
	current_health = max_health
	speed = 80*boost
	min_range = 200
	attack_range = 400
	damage = 3*min(boost,1.5)
	attack_cooldown = 1.5
	bullet_speed = 200*min(boost,1.5)
	default_bullet = load("res://projectiles/basic_bullet_spirit.tscn")
	score = 5
	super()

func _on_attack(_direction: Vector2) -> bool:
	if not super(_direction): return false
	fire_bullet(_direction,bullet_speed,damage,default_bullet)
	return true
