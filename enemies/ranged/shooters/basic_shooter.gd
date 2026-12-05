extends "res://enemies/superclasses/enemy_shooter.gd"

var base_speed: float = 200
const base_attack_cooldown: float = 1
var used_ability: bool = false
func _ready() -> void:
	title = "Devout follower"
	weapon_desc = "Salt shaker- fires a single shot from medium range."
	ability_desc = "Increases firing speed, movement speed and grants death immunity for a period."
	desc = "'Stop calling me a newbie!' says the Devout follower who only joined the faith a couple of days ago. 'See? Using salt to splash spirits totally works!'\n'...What do you mean I got scammed?'"
	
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
	bullet_speed = 500
	#damage
	damage = 6
	#how long the ability lasts
	ability_duration = 2
	default_bullet = load("res://projectiles/basic_bullet_salt.tscn")

##This method describes how the enemy attacks
func _on_attack(direction: Vector2) -> bool:
	if not super(direction): return false
	fire_bullet(direction, bullet_speed, damage, default_bullet)
	return true

func _on_take_damage(num: float, pos : Vector2 = global_position) -> void:
	#at less than half hp, use ability.
	if current_health - num <= max_health*0.5 and $ability_cooldown.is_stopped() and state != "possessed" and not used_ability:
		_on_ability()
	super(num, pos)

func _on_possession() -> void:
	super()
	ability_duration *= 2
	base_speed *= 1.5

func _on_ability() -> bool:
	if not super(): return false
	used_ability = true
	speed *= 1.5
	attack_cooldown /= 1.5
	immortal = true
	$halo.visible = true
	$attack_cooldown.stop()
	if Options.particle_toggled("Holy"):
		$CrossHaloParticle.emitting = true
	return true

func _on_ability_active_timeout() -> void:
	super()
	speed = base_speed
	attack_cooldown = base_attack_cooldown
	immortal = false
	$halo.visible = false
	$CrossHaloParticle.emitting = false
