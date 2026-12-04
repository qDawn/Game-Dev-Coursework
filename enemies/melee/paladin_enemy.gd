extends "res://enemies/superclasses/melee_enemy.gd"

const max_ability_speed: float = 410
#Attacks faster during ability
const ability_attack_cooldown : float = 0.8
#Swings faster during ability
const ability_swing_speed: float = 0.15
#Attacks from further away during ability
const ability_min_range: float = 130
#ability changes weapon
const GREATSWORD_SPRITE = preload("uid://yj1f8xt3sy6")
const SPEAR_SPRITE = preload("uid://dwafnjrm73lc5")


const base_min_range: float = 80
const base_speed: float = 200
const base_attack_cooldown: float = 1.2
const max_barrier_health: float = 16 
const ability_range: float = 400

var barrier_health : float = max_barrier_health

func _ready() -> void:
	super()
	max_health = 35
	current_health = 35
	speed = base_speed
	min_range = base_min_range
	attack_range = 150
	damage = 10
	attack_cooldown = 1.2
	ability_duration = 4

func _process(delta: float) -> void:
	super(delta)
	if state != "possessed" and state != "dead" and global_position.distance_to(target.global_position) < ability_range:
		_on_ability()
	if barrier_health > 0: speed = min(max_ability_speed, speed + 50*delta)

func _on_ability() -> bool:
	if not super(): return false
	attack_cooldown = ability_attack_cooldown
	min_range = ability_min_range
	barrier_health = max_barrier_health

	#show barrier
	$barrier.show()
	$weapon/spr.texture = GREATSWORD_SPRITE
	$weapon_collision/melee_collision_area/CollisionShape2D.scale = Vector2(1.2,1.2)
	return true

func _on_ability_active_timeout() -> void:
	speed = base_speed
	attack_cooldown = base_attack_cooldown
	min_range = base_min_range
	barrier_health = 0
	$barrier.hide()
	$weapon/spr.texture = SPEAR_SPRITE
	$weapon_collision/melee_collision_area/CollisionShape2D.scale = Vector2(1,1)
	super()

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	#barrier absorbs the damage. If damage exceeds barrier health, enemy takes remaining damage
	if barrier_health > 0:
		barrier_health = barrier_health - d
		#Barrier removes when health <= 0 and damage is taken when damage > 0
		if barrier_health <=0:
			$barrier.hide()
		if barrier_health < 0:
			super(-barrier_health)
	else:
		super(d, pos)
