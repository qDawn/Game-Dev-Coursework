extends CharacterBody2D
class_name Player

signal take_damage
signal heal
signal cancel_possession
signal break_possession

const PLAYER_BULLET = preload("uid://3ly6jrkrfrb3")

const base_max_health : float = 4
var max_health: float = 4
var current_health: float = max_health
var possession_target: Enemy = null
var possession_locked: bool = false

const BASE_SPEED: float = 400
var speed: float = BASE_SPEED
var ability_cooldown: float = 5
var ability_duration: float = 3

func _ready() -> void:
	connect("take_damage",_on_take_damage)
	connect("break_possession",_on_break_possession)
	connect("cancel_possession", _on_cancel_possession)
	difficulty_scale()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if current_health <= 0: return
	
	#movement logic
	if not possession_target: 
		velocity = get_player_direction()*speed*delta
		var collision: KinematicCollision2D = move_and_collide(velocity)
		if collision:
			move_and_collide(collision.get_remainder().slide(collision.get_normal()))
	else: 
		global_position = possession_target.global_position
		velocity = possession_target.velocity
	
	#attacking logic
	if Input.is_action_pressed('shoot'):
		var direction: Vector2 = global_position.direction_to(get_global_mouse_position())
		_on_attack(direction)
	
	#ability logic
	if Input.is_action_just_pressed('ability'):
		_on_ability()

	#possession logic
	if Input.is_action_just_pressed('possess') and not possession_target and not possession_locked:
		_on_possession()

	#possession cancel logic
	if Input.is_action_just_pressed('cancel_possession') and possession_target:
		_on_cancel_possession()


func _on_take_damage(_damage: int, pos : Vector2 = global_position) -> void:
	if not $invincible_timer.is_stopped(): return
	current_health -= 1
	
	#send a signal to the HUD
	$'../cam/ui'.emit_signal("health_changed")
	spawn_blood_particle(pos, "Blood")
	$damage_sfx.play()
	$'../cam/ui'.flash_vignette(Color.RED)
	
	if current_health <= 0:
		$"..".emit_signal("gameover")
		queue_free()
		return
		
	_on_start_invincibility(1)
	if current_health == 1: $low_health_sfx.play()
	
func _on_heal(qty : int) -> void:
	current_health = min(current_health + qty, max_health)
	$AbsorbingSoulParticle.restart()
	$'../cam/ui'.emit_signal("health_changed")

## If the player is possessing an enemy, that enemy will attack. If not the player shoots a bullet
func _on_attack(direction: Vector2) -> bool:
	if $attack_cooldown.is_stopped(): 
		$attack_cooldown.start()
		if possession_target:
			#Possessed enemy attacks
			possession_target.emit_signal('attack', direction)
		else:
			#Spawns a bullet
			var bullet: Area2D = PLAYER_BULLET.instantiate()
			bullet.global_position = global_position
			bullet.direction = direction
			bullet.speed = 500
			get_tree().current_scene.add_child(bullet)
			$attack_cooldown.start()
			$attack_sfx.play()
		return true
	return false
	
## If the player is possessing an enemy, the enemy's ability will be tried to used
##Otherwise player's invincibility ability will be tried to use
func _on_ability() -> bool: 
	if possession_target:
		if possession_target.get_ability_cooldown() >= 1:
			possession_target.emit_signal('ability')
			return true
	elif $ability_cooldown.is_stopped() and $ability_active.is_stopped(): 
		$ability_active.start()
		$ability_visual_effect.start()
		_on_start_invincibility(ability_duration)
		$ability_active.start(ability_duration)
		$ability_sfx.play()
		return true
	return false

func _on_possession():
	var available_hosts: Array[Node2D] = []
	# Only dead enemies that are in a certain range can be possessed
	for body in $possession_range.get_overlapping_bodies():
		if body.get("state") == "dead" and body.get("possessable"):
			available_hosts.append(body)

	if available_hosts:
		var selected_host: Node2D = available_hosts[0]
		# The host that is located the closest to the mouse position will be selected
		for host in available_hosts:
			if get_global_mouse_position().distance_to(host.global_position) < get_global_mouse_position().distance_to(selected_host.global_position):
				selected_host = host
		
		#Check if host is still valid
		if !selected_host:	return
		#if the player was using ability
		if not $ability_active.is_stopped():
			_on_ability_active_timeout()
		#if the player was invincible
		if not $invincible_timer.is_stopped():
			_on_invincible_timer_timeout()
		
		
		#make player invisible and disable hitbox
		$sprite.visible = false
		$hitbox.disabled = true
		#set the possession target
		possession_target = selected_host
		#send a signal to the target to let it know that it is possessed.
		selected_host.emit_signal('possession')

		$possession_sfx.stream = load("res://assets/sounds/sfx/possession_sfx.ogg")
		$possession_sfx.play()

func _on_cancel_possession():
	#delete enemy
	possession_target._on_cancel_possession()
	#reset the possession target
	possession_target = null
	#reset visibility and hitbox
	$sprite.visible = true
	$hitbox.disabled = false
	#reset ability cooldown immediately
	$ability_active.stop()
	$ability_cooldown.stop()
	
	$possession_sfx.stream = load("res://assets/sounds/sfx/cancel_possession.ogg")
	$possession_sfx.play()

func _on_invincible_timer_timeout() -> void:
	speed = BASE_SPEED
	$sprite.self_modulate = Color(1,1,1,1)
	set_collision_layer_value(1,true)

func _on_start_invincibility(duration: float) -> void:
	speed *= 1.2
	$sprite.self_modulate = Color(1,1,1,0.5)
	set_collision_layer_value(1,false)
	$invincible_timer.start(duration)

func _on_break_possession() -> void:
	#brief invincibility
	_on_start_invincibility(0.5)
	$ability_cooldown.start(ability_cooldown)
	#reset visibility and hitbox
	$sprite.visible = true
	$hitbox.set_deferred("disabled", false)
	#reset the possession target
	possession_target = null
	
	$possession_sfx.stream = load("res://assets/sounds/sfx/possession_break.ogg")
	$possession_sfx.play()

func _on_ability_active_timeout() -> void:
	$ability_cooldown.start(ability_cooldown)
	$ability_visual_effect.stop()
	
## Method to get the current ability cooldown/active remaining time.
func get_ability_cooldown() -> float:
	if possession_target: return possession_target.get_ability_cooldown()
	if not $ability_active.is_stopped():
		return $ability_active.time_left/$ability_active.wait_time
	elif not $ability_cooldown.is_stopped():
		return 1-$ability_cooldown.time_left/$ability_cooldown.wait_time
	return 1

## Method to get the attack cooldown remaining time.
func get_attack_cooldown() -> float:
	if possession_target: 
		return possession_target.get_attack_cooldown()
	if not $attack_cooldown.is_stopped():
		return ($attack_cooldown.wait_time - $attack_cooldown.time_left)/$attack_cooldown.wait_time
	else:
		return 1

func difficulty_scale() -> void:
	max_health = round(base_max_health / PlayerInfo.difficulty)
	current_health = max_health

##Method to get the player's direction according to the input
func get_player_direction() -> Vector2:
	var direction: Vector2 = Vector2.ZERO
	#horizontal movement
	if Input.is_action_pressed("move_right"): direction.x += 1
	if Input.is_action_pressed("move_left"): direction.x -= 1
	#vertical movement
	if Input.is_action_pressed("move_up"): direction.y -= 1
	if Input.is_action_pressed("move_down"): direction.y += 1
	return direction.normalized()

func spawn_particle(particle : PackedScene, pos : Vector2, type : String) -> void:
	if Options.particle_toggled(type):
		var p : GPUParticles2D = particle.instantiate()
		p.global_position = pos
		p.restart()
		get_tree().current_scene.add_child(p)

#Spirit Blood particles uses local coordinates hence drawn near the player at all times
func spawn_blood_particle(pos : Vector2, type: String) -> void:
	if Options.particle_toggled(type):
		$SpiritBloodParticle.global_position = pos
		$SpiritBloodParticle.restart()

func _on_ability_visual_effect_timeout() -> void:
	if not $ability_active.is_stopped():
		var after_image: VisualEffect = load("res://ui/visual_effect.tscn").instantiate()
		after_image.global_position = $sprite.global_position
		after_image.texture = $sprite.texture
		after_image.scale = $sprite.scale
		after_image.expiry_time = 0.1
		after_image.self_modulate = Color(0.8,0.8,0.8,0.2)
		after_image.z_index = -1
		get_tree().current_scene.call_deferred("add_child", after_image)
