extends "res://projectiles/basic_bullet.gd"

const BASIC_BULLET_FIRE = preload("uid://nkiaknfpp7mb")
var split_qty = 3

func _on_expiry_timer_timeout() -> void:
	for i in range(int(-split_qty/2.0),int((split_qty+1)/2.0)):
		var b: BasicBullet = BASIC_BULLET_FIRE.instantiate()
		b.global_position = global_position
		b.direction = direction.rotated(PI/18*i)
		b.damage = damage/2
		b.speed = speed*1.1
		b.scale *= 0.5
		b.piercing = 2
		b.attacking_group = attacking_group
		get_tree().current_scene.call_deferred("add_child",b)
	queue_free()
