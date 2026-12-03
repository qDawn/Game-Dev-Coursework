extends "res://enemies/superclasses/enemy.gd"

var roll_speed: float = 250
var possessed_speed_bonus: float = 1.5
var drift: float = 0.5
var hit_cooldown: float = 0.5
var hit_zone_scale: float = 1.25
var spin_speed: float = 6.0

var bounce_boost: float = 1.5
var boost_recovery: float = 300
var squash_amount: float = 0.7
var enemy_squash_amount: float = 0.5

var armour: float = 0.5
var ability_armour: float = 0.8
var ability_speed_bonus: float = 1.4
var ability_bounce_bonus: float = 1.5

var roll_velocity: Vector2 = Vector2.ZERO
var boost_speed: float = 0
var hit_area: Area2D
var sprite_base_scale: Vector2
var squash_tween: Tween

func _ready() -> void:
	super()
	max_health = 30
	current_health = 30
	damage = 3
	ability_duration = 3
	ability_cooldown = 6
	attack_range = 0
	sprite_base_scale = $sprite.scale
	hit_particle = preload("uid://2xaovhhue8xj")

	roll_velocity = Vector2.from_angle(randf() * TAU) * roll_speed

func _on_possession() -> void:
	super()
	max_health *= 1.5
	current_health = max_health
	roll_speed = 400
	drift = 1.2
	
func _process(delta: float) -> void:
	super(delta)
	if state != 'dead':
		$sprite.rotation += spin_speed * delta

func _physics_process(delta: float) -> void:
	if state == 'dead':
		super(delta)
		return
	if effects.has("stun"): return
	
	var wanted: Vector2
	var turn: float
	var cruise
	if state == "alive":
		if target: wanted = target.global_position - global_position
		else: return
	if state == "possessed": 
		wanted = get_tree().current_scene.get_node('%Player').get_player_direction()
			
	turn = drift
	cruise = roll_speed
	roll_velocity = roll_velocity.normalized() * (cruise + boost_speed)
	if not $ability_active.is_stopped(): cruise *= ability_speed_bonus
			
	if wanted != Vector2.ZERO:
		var angle: float = roll_velocity.angle_to(wanted)
		roll_velocity = roll_velocity.rotated(clampf(angle, -turn * delta, turn * delta))

	boost_speed = move_toward(boost_speed, 0, boost_recovery * delta)

	var motion: Vector2 = roll_velocity * delta
	if effects.has("slow"): motion *= 0.5
	velocity = motion
	var collision: KinematicCollision2D = move_and_collide(motion)
	if collision: _bounce(collision, cruise)
	
func _bounce(collision: KinematicCollision2D, cruise: float) -> void:
	roll_velocity = roll_velocity.bounce(collision.get_normal())

	var spring: float = bounce_boost
	if not $ability_active.is_stopped(): spring *= ability_bounce_bonus
	boost_speed = cruise * spring
	if squash_tween: squash_tween.kill()
	$sprite.scale = sprite_base_scale * squash_amount
	squash_tween = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	squash_tween.tween_property($sprite, "scale", sprite_base_scale, 0.4)
	
func _touch_damage() -> void:
	for body in $damage_area.get_overlapping_bodies():
		if is_in_group("enemy") and body.is_in_group("ally") or is_in_group("ally") and body.is_in_group("enemy"):
			if body != self:
				body.emit_signal("take_damage", damage)

func on_hit_particle(pos : Vector2) -> void:
	spawn_particle(hit_particle, pos, "Impact")

func _on_damage_timer_timeout() -> void:
	if self.current_health > 0:
		_touch_damage()
