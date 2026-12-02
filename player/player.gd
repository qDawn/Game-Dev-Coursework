extends CharacterBody2D
class_name Player

signal take_damage
signal cancel_possession
signal break_possession

const PLAYER_BULLET = preload("uid://3ly6jrkrfrb3")

const BASE_SPEED: float = 400
var speed: float = BASE_SPEED
var ability_cooldown: float = 5
var ability_duration: float = 3

func _ready() -> void:
	connect("take_damage",_on_take_damage)
	connect("break_possession",_on_break_possession)
	connect("cancel_possession", _on_cancel_possession)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	#movement logic
	if not PlayerInfo.possession_target: 
		velocity = PlayerInfo.get_player_direction()*speed*delta
		move_and_collide(velocity)
	else: 
		global_position = PlayerInfo.possession_target.global_position
		velocity = PlayerInfo.possession_target.velocity
	
	#attacking logic
	if Input.is_action_pressed('shoot'):
		var direction: Vector2 = global_position.direction_to(get_global_mouse_position())
		_on_attack(direction)
	
	#ability logic
	if Input.is_action_just_pressed('ability'):
		_on_ability()

	#possession logic
	if Input.is_action_just_pressed('possess') and not PlayerInfo.possession_target and not PlayerInfo.possession_locked:
		_on_possession()

	#possession cancel logic
	if Input.is_action_just_pressed('cancel_possession') and PlayerInfo.possession_target:
		_on_cancel_possession()

func _on_take_damage(_damage: int) -> void:
	if not $invincible_timer.is_stopped(): return
	PlayerInfo.take_damage(1)
	if PlayerInfo.current_health <= 0:
		$"..".emit_signal("gameover")
		return
	_on_start_invincibility(1)
	#send a signal to the HUD
	$'../cam/ui'.emit_signal("health_changed")

func _on_attack(direction: Vector2) -> bool:
	if $attack_cooldown.is_stopped(): 
		$attack_cooldown.start()
		if PlayerInfo.possession_target:
			PlayerInfo.possession_target.emit_signal('attack', direction)
		else:
			var bullet: Area2D = PLAYER_BULLET.instantiate()
			bullet.global_position = global_position
			bullet.direction = direction
			bullet.speed = 500
			get_tree().current_scene.add_child(bullet)
			$attack_cooldown.start()
		return true
	return false
	
func _on_ability() -> bool: 
	if PlayerInfo.possession_target:
		if PlayerInfo.possession_target.get_ability_cooldown() >= 1:
			PlayerInfo.possession_target.emit_signal('ability')
			return true
	elif $ability_cooldown.is_stopped() and $ability_active.is_stopped(): 
		$ability_active.start()
		_on_start_invincibility(ability_duration)
		$ability_active.start(ability_duration)
		return true
	return false

func _on_possession():
	var available_hosts: Array[Node2D] = []
	for body in $possession_range.get_overlapping_bodies():
		if body.get("state") == "dead" and body.get("possessable"):
			available_hosts.append(body)

	if available_hosts:
		var selected_host: Node2D = available_hosts[0]
		for host in available_hosts:
			if get_global_mouse_position().distance_to(host.global_position) < get_global_mouse_position().distance_to(selected_host.global_position):
				selected_host = host
		#make player invisible and disable hitbox
		$sprite.visible = false
		$hitbox.disabled = true
		#set the possession target
		PlayerInfo.possession_target = selected_host
		#send a signal to the target to let it know that it is possessed.
		selected_host.emit_signal('possession')
		#if the player was using ability
		_on_invincible_timer_timeout()

func _on_cancel_possession():
	#delete enemy
	PlayerInfo.possession_target.immortal = false
	PlayerInfo.possession_target._on_defeat()
	#reset the possession target
	PlayerInfo.possession_target = null
	#Target is updated for all enemies 
	for enemy : Enemy in get_tree().get_nodes_in_group("enemy"):
		enemy._on_retarget_cooldown_timeout()
	#reset visibility and hitbox
	$sprite.visible = true
	$hitbox.disabled = false
	#reset ability cooldown immediately
	$ability_cooldown.stop()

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
	PlayerInfo.possession_target = null

func _on_ability_active_timeout() -> void:
	$ability_cooldown.start(ability_cooldown)
	
#Method to get the current ability cooldown/active remaining time.
func get_ability_cooldown() -> float:
	if PlayerInfo.possession_target: return PlayerInfo.possession_target.get_ability_cooldown()
	if not $ability_active.is_stopped():
		return $ability_active.time_left/$ability_active.wait_time
	elif not $ability_cooldown.is_stopped():
		return 1-$ability_cooldown.time_left/$ability_cooldown.wait_time
	return 1

func on_hit_particle(pos :Vector2) -> void:
	pass
