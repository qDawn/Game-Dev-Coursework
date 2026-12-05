extends "res://enemies/superclasses/enemy_shooter.gd"

const BASE_BURST_MAX_COUNT: int = 3
const BASE_ATTACK_COOLDOWN: float = 2
const BASE_INACCURACY: float = 1.2

var burst_max_count: int = 3
var burst_current_count: int = 0
var enhance_count: int = 0
## Probability that the ability automatically activates
var activation_chance: float = 0.1

var sprites: Array[CompressedTexture2D] = [load("res://assets/sprites/enemies/monk.png"), load("res://assets/sprites/enemies/monk_ability_1.png"),
											load("res://assets/sprites/enemies/monk_ability_2.png"), load("res://assets/sprites/enemies/monk_ability_3.png")]

func _ready() -> void:
	title = "Monk"
	weapon_desc = "Mala beads- fires a burst of shots from a medium range."
	ability_desc = "Increases burst count, and attack speed. Can stack up to 3 times. Passive: Every attack has a 10% chance to activate the ability."
	desc = "NOT DONE YET"
	
	super()
	max_health = 20
	current_health = 20
	speed = 220
	min_range = 250
	attack_range = 350
	attack_cooldown = 2
	damage = 4
	attack_cooldown = BASE_ATTACK_COOLDOWN
	bullet_speed = 700
	ability_duration = 4
	inaccuracy = BASE_INACCURACY
	default_bullet = load("res://projectiles/basic_bullet_bead.tscn")

func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	if randf() <= activation_chance and enhance_count < 3: enhance()
	burst_current_count = 0
	$burst_timer.start()
	return true

func _on_burst_timer_timeout() -> void:
	#if the max burst has been reached, stop calling itself
	if state == "dead" or burst_current_count == burst_max_count: return
	#spawn bullet
	var direction: Vector2 = Vector2.from_angle($weapon.rotation)
	fire_bullet(direction,bullet_speed,damage,default_bullet)
	burst_current_count += 1
	$burst_timer.start()

func _on_ability() -> bool:
	if not super(): return false
	enhance()
	return true

func enhance() -> void:
	if enhance_count < 3:
		$ability_active.start(ability_cooldown)
		enhance_count += 1
		burst_max_count += 1
		attack_cooldown -= 0.5
		$sprite.texture = sprites[enhance_count]

func _on_ability_active_timeout() -> void:
	super()
	burst_max_count = BASE_BURST_MAX_COUNT
	attack_cooldown = BASE_ATTACK_COOLDOWN
	inaccuracy = BASE_INACCURACY
	enhance_count = 0
	$sprite.texture = sprites[enhance_count]

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	super(d, pos)
	if state == "dead":
		_on_ability_active_timeout()

func _on_possession() -> void:
	super()
	ability_duration *= 1.5
	activation_chance *= 2
