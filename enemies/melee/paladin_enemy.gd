extends "res://enemies/superclasses/melee_enemy.gd"

const BARRIER_BREAK_PARTICLE = preload("uid://drm25mgtuv5nn")
#Attacks faster during ability
const ability_attack_cooldown : float = 0.8
#Swings faster during ability
const ability_swing_speed: float = 0.15
#Attacks from further away during ability
const ability_min_range: float = 130
#ability changes weapon
const GREATSWORD_SPRITE = preload("uid://yj1f8xt3sy6")
const SPEAR_SPRITE = preload("uid://dwafnjrm73lc5")
const SPARK_PARTICLE = preload("uid://2xaovhhue8xj")

const base_min_range: float = 80
var base_speed: float = 150
var base_damage: float = 6
var base_attack_cooldown: float = 1.2
var max_barrier_health: float = 10
const ability_range: float = 400

var barrier_health : float = max_barrier_health

var default_sprite: Resource = load("res://assets/sprites/enemies/knight.png")
var mounted_sprite: Resource = load("res://assets/sprites/enemies/knight_mounted.png")

func _ready() -> void:
	max_health = 35
	current_health = 35
	speed = base_speed
	min_range = base_min_range
	attack_range = 150
	damage = base_damage
	attack_cooldown = 1.2
	ability_duration = 4
	$sprite.texture = default_sprite
	score = 50
	super()

func _process(delta: float) -> void:
	super(delta)
	if not $ability_active.is_stopped() and effects:
		effects.clear()

func _on_ability() -> bool:
	if not super(): return false
	attack_cooldown = ability_attack_cooldown
	min_range = ability_min_range
	barrier_health = max_barrier_health
	damage = base_damage * 1.5
	speed = base_speed*2
	
	#change sprite
	$sprite.texture = mounted_sprite
	
	#change collision shape
	$collision_shape.call_deferred("set_disabled",true)
	$mounted_collision_shape.call_deferred("set_disabled",false)
	
	#dialogue
	var dialogue_tween: Tween = create_tween()
	dialogue_tween.tween_property($ability_dialogue,"self_modulate:a",1,0.5)
	dialogue_tween.tween_property($ability_dialogue,"self_modulate:a",0,2)
	
	#show barrier and change to greatsword weapon
	$barrier.show()
	$weapon.position.y = -40
	$weapon_collision.position.y = -40
	$weapon/spr.texture = GREATSWORD_SPRITE
	$weapon_collision/melee_collision_area/CollisionShape2D.scale = Vector2(1.8,1.2)
	
	#reset attack cooldown
	$attack_cooldown.stop()
	
	return true

func _on_possession() -> void:
	base_speed *= 1.5
	base_damage *= 1.5
	max_barrier_health *= 1.2
	ability_duration *= 1.5
	super()

func _on_ability_active_timeout() -> void:
	speed = base_speed
	attack_cooldown = base_attack_cooldown
	min_range = base_min_range
	damage = base_damage
	barrier_health = 0
	spawn_particle(BARRIER_BREAK_PARTICLE, global_position, "Impact")
	$ability_down.play()
	#change sprite
	$sprite.texture = default_sprite
	
	#change collision shape
	$collision_shape.call_deferred("set_disabled",false)
	$mounted_collision_shape.call_deferred("set_disabled",true)
	
	#hide barrier and return to spear weapon
	$barrier.hide()
	$weapon.position.y = 0
	$weapon_collision.position.y = 0
	$weapon/spr.texture = SPEAR_SPRITE
	$weapon_collision/melee_collision_area/CollisionShape2D.scale = Vector2(1,1)
	super()

# If a projectile entered the barier and is not in the same enemy/ally group, it is removed if barrier is present.
func _on_barrier_area_entered(area: Node2D) -> void:
	if $ability_active.is_stopped() or barrier_health <= 0: return
	if area.is_in_group("projectile") and ((is_in_group("enemy") and area.attacking_group == "enemy") or (is_in_group("ally") and area.attacking_group == "ally")):
		#Projectile is removed only when the barrier absorbed the damage
		if barrier_take_damage(area.damage, area.global_position):
			area.queue_free()
		
func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	#Barrier takes damage before the enemy
	if !$ability_active.is_stopped() and barrier_health > 0:
		barrier_take_damage(d)
	else:
		super(d, pos)
		if state == 'alive' and $ability_cooldown.is_stopped() and current_health/max_health < 0.5:
			_on_ability()

func _on_defeat() -> void:
	super()
	if not $ability_active.is_stopped():
		$ability_active.stop()
		_on_ability_active_timeout()


## Method to check if the barrier absorbed damage. Returns true if the barrier absorbed the damage. False otherwise
func barrier_take_damage(d : float, pos : Vector2 = global_position) -> bool:
	if $ability_active.is_stopped() or barrier_health <= 0: return false
	barrier_health = barrier_health - d
	#Barrier fully absorbs the final damage before breaking
	if barrier_health <=0:
		$barrier.hide()
		speed += 50
		attack_cooldown -= 0.1
		spawn_particle(BARRIER_BREAK_PARTICLE, pos, "Impact")
	else:
		spawn_particle(SPARK_PARTICLE, pos, "Impact")
	return true
