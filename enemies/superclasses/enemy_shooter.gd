extends "res://enemies/superclasses/enemy.gd"

var default_bullet: Resource = preload("uid://mq4hucp4nyfe")

##how fast its bullets move
var bullet_speed: int = 500
##how inaccurate the bullets are
var inaccuracy: float = 1

##Method to fire a bullet.
func fire_bullet(direction: Vector2, b_speed: float, b_damage: float, bullet_type: Resource) -> Area2D:
	var b: BasicBullet = bullet_type.instantiate()
	b.global_position = $weapon/spr/origin.global_position
	b.direction = Vector2.from_angle(direction.angle() + randf_range(-PI/36*inaccuracy, PI/36*inaccuracy))
	
	if is_in_group("ally"): 
		b.attacking_group = "enemy"
		# Harder difficulty doesn't decrease bullet damage and speed
		b.damage = max(b_damage, b_damage / difficulty)
		b.speed = max(b_speed, b_speed / difficulty)
	else: 
		b.attacking_group = "ally"
		b.damage = b_damage * difficulty
		b.speed = b_speed * difficulty
	get_tree().current_scene.add_child(b)
	$shoot_sfx.play()
	return b

func difficulty_scale() -> void:
	super()
	inaccuracy = inaccuracy / difficulty
