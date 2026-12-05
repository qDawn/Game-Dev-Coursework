extends "res://enemies/superclasses/enemy_shooter.gd"

const HOMING_BULLET = preload("uid://opb7dv63vy0u")
var bullet_piercing: int = 2

func _ready() -> void:
	title = "Priest"
	weapon_desc = "Silver cross- fires a single powerful shot from long range"
	ability_desc = "Increased piercing and homing bullets."
	desc = 'NOT DONE YET'
	
	super()
	max_health = 20
	current_health = 20
	speed = 200
	min_range = 400
	attack_range = 600
	attack_cooldown = 2.5
	bullet_speed = 1000
	damage = 15
	ability_duration = 7
	ability_cooldown = 12
	
	
##This method describes how the enemy attacks
func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	
	var b: Area2D = fire_bullet(direction, bullet_speed, damage, default_bullet) if $ability_active.is_stopped() else fire_bullet(direction, bullet_speed, damage, HOMING_BULLET)
	b.emit_signal("add_effect","slow",2)
	b.piercing = bullet_piercing
	
	if randf() <= 0.2:
		_on_ability()
	return true

func _on_ability() -> bool:
	if not super(): return false
	attack_cooldown = 2
	bullet_piercing = 3
	$halo.visible = true
	return true

func _on_ability_active_timeout() -> void:
	super()
	attack_cooldown = 3
	bullet_piercing = 2
	$halo.visible = false

func _on_possession() -> void:
	super()
	ability_duration *= 1.5
