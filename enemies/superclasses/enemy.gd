extends CharacterBody2D
class_name Enemy

signal attack
signal ability
signal take_damage
signal heal
signal take_effect
signal possession

#health
var max_health: float = 10
var current_health: float = 10

@export var theme: AudioStream

## how fast the enemy moves
var speed: float = 200
## how close the enemy moves to the player
var min_range: float = 200
## how far the enemy attacks from
var attack_range: float = 500
## how long the attack cooldown is
var attack_cooldown: float = 1
## how much damage the enemy does
var damage: float = 5
## How long the ability cooldown is
var ability_cooldown: float = 6
## how long the ability lasts
var ability_duration: float = 0.01
## maximum time the enemy hesitates before attacking
var max_hesitation: float = 1.25
## valid states include: 'alive', 'dead', 'possessed'
var state: String = 'alive'
## Whether the enemy is possessable or not
var possessable: bool = true
## How much the enemy is worth, score-wise
var score: int = 10
## How difficult the enemy is
var difficulty : float = 1
## if the enemy is immortal
var immortal: bool = false

## Stores effects of the enemy. Format: {name: duration}
var effects : Dictionary[String,float] = {}
#whether the enemy is currently attacking
var attacking : bool = false
#how fast the enemy can move its weapon
var aim_speed : float = 5
#whether the enemy is currently moving weapon to aim
var target: CharacterBody2D
#particle effect for when enemy dies
var hit_particle = preload("uid://dhb54tnq2tis2")
#The rate that which health packs spawn.
var health_pack_spawn_rate : float = 0.05
func _ready() -> void:
	connect("attack",_on_attack)
	connect("ability",_on_ability)
	connect("take_damage",_on_take_damage)
	connect("heal",_on_heal)
	connect("take_effect",_on_take_effect)
	connect("possession",_on_possession)
	if not possessable and not is_in_group("ally"): $sprite/aura.visible = true
	else: $sprite/aura.visible = false
	_on_retarget_cooldown_timeout()
	
	$nav.target_desired_distance = min_range
	$nav.max_speed = speed
	difficulty_scale()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if state != 'dead':
		var direction: Vector2
		var distance: float
		if state == 'possessed':
			direction = global_position.direction_to(get_global_mouse_position())
			aim(direction)
		elif target:
			direction = global_position.direction_to(target.global_position)
			aim(direction)
			distance = global_position.distance_to(target.global_position)
			#if player is in attack range, attack
			if distance <= attack_range and $attack_cooldown.is_stopped() and $hesitation_timer.is_stopped() and not effects.has("stun"):
				$exclamation.visible = true
				$hesitation_timer.start(randf_range(0.1,max_hesitation))
	else:
		#update the corpse timer bar with the time left to possess
		$corpse_timer.value = $possession_window.time_left

func _physics_process(_delta: float) -> void:
	# Skip if enemy is dead or stunned in effects
	if state == "dead" or (not target and state != 'possessed'): return
	if effects.has("stun"): return
	var direction: Vector2 = Vector2.ZERO
	if state == 'alive':
		var distance: float = global_position.distance_to(target.global_position)
		if abs(distance - min_range) < 10: pass
		elif distance > min_range:
			$nav.target_position = target.global_position
			var next_position: Vector2 = $nav.get_next_path_position()
			direction = global_position.direction_to(next_position)
		elif distance < min_range:
			direction = global_position.direction_to(target.global_position) * -0.5
		if effects.has("slow"): direction *= 0.5
		if $nav.avoidance_enabled:
			$nav.set_velocity(direction*speed)
		else:
			velocity = direction*speed
			move_and_slide()
			
	elif state == 'possessed':
		#move in the direction the player moves
		velocity = get_tree().current_scene.get_node('%Player').get_player_direction()*speed
		if effects.has("slow"): velocity *= 0.5
		move_and_slide()

##This method describes how the enemy attacks. Returns true if successful. False otherwise.
func _on_attack(_direction: Vector2) -> bool:
	if $attack_cooldown.is_stopped() and not effects.has("stun"):
		$attack_cooldown.start(attack_cooldown)
		if effects.has("bleed"): _on_take_damage(damage)
		return true
	return false

##This method describes what the enemy does for its ability. Returns true if successful. False otherwise.
func _on_ability() -> bool: 
	if $ability_cooldown.is_stopped() and $ability_active.is_stopped() and not effects.has("silence"):
		$ability_sfx.play()
		$ability_active.start(ability_duration)
		$ability_visual_effect.start()
		return true
	return false

##This method describes the interaction when an enemy takes damage. Damage is rounded to one decimal place.
func _on_take_damage(qty: float, pos : Vector2 = global_position) -> void:
	qty = round(qty*10)/10
	current_health -= qty
	$damage_sfx.play()
	if immortal and current_health <= 0: current_health = 1
	#Death particle spawns when enemy dies. Normal blood particle otherwise
	if current_health <= 0:
		spawn_particle(hit_particle, pos, "Blood") 
		_on_defeat()
	else:
		spawn_hit_particle(pos)
	#damage indication
	if not state == "dead":
		var tween_damage: Tween = get_tree().create_tween()
		tween_damage.tween_property($sprite,"self_modulate",Color(1,0,0),0.1)
		tween_damage.tween_property($sprite,"self_modulate",Color(1,1,1),0.1)
	var damage_ui: Label = preload("res://ui/damage_ui.tscn").instantiate()
	damage_ui.text = str(qty)
	damage_ui.global_position = Vector2(global_position.x+20,global_position.y-20)
	get_tree().current_scene.add_child(damage_ui)

##This method describes the interaction when an enemy heals. heal is rounded to one decimal place.
func _on_heal(qty: float) -> void:
	if not state == "dead":
		qty = round(qty*10)/10
		current_health = min(current_health+qty,max_health)
		var damage_ui: Label = preload("res://ui/damage_ui.tscn").instantiate()
		damage_ui.text = "+%s" % qty
		damage_ui.global_position = Vector2(global_position.x+20,global_position.y-20)
		damage_ui.add_theme_color_override("font_color",Color(0,1,0,1))
		get_tree().root.add_child(damage_ui)

##This method describes what happens when the enemy's ability runs out.
func _on_ability_active_timeout() -> void:
	$ability_cooldown.start(ability_cooldown)
	$ability_visual_effect.stop()

##This method describes what happens when the enemy's ability cooldown ends.
func _on_ability_cooldown_timeout() -> void:
	pass

##This method describes what happens when the enemy's possession window timer runs out.
func _on_possession_window_timeout() -> void:
	queue_free()

##This method describes what happens when the enemy is possessed.
func _on_possession() -> void:
	#stop the deletion from not being possessed.
	$possession_window.stop()
	#set the state to possessed.
	state = 'possessed'
	#reset the collision layers (so the possessed enemy can take damage again
	set_collision_layer_value(1,true)
	set_collision_layer_value(2,false)
	#make the sprite visible again
	$sprite.self_modulate = Color(1,1,1,1)
	#bleed tints modulate and leaves it on the corpse
	$sprite.modulate = Color.WHITE
	#recover hp + bonus hp
	max_health *= 1.5 / difficulty
	current_health = max_health
	#reset effects
	effects.clear()
	update_status_label()
	#damage bonus
	damage *= 1.5
	#speed bonus
	speed *= 1.5
	#start decaying
	$decay_timer.start()
	#remove from enemy group
	remove_from_group("enemy")
	#add to player group
	add_to_group("ally")
	#hide the corpse timer bar
	$corpse_timer.hide()
	
	var theme_player: ThemePlayer = get_tree().current_scene.get_node_or_null("theme_player")
	if theme and theme_player:
		theme_player.play_theme(theme)
		
	#add to score
	get_tree().current_scene.add_score(score*1.2*PlayerInfo.difficulty)
	get_tree().current_scene.increment_possessions()

##This method describes what happens if the player cancels possessing this enemy.
func _on_cancel_possession() -> void:
	if $ability_sfx.playing:
		$ability_sfx.stop()
		$ability_sfx.emit_signal("finished")
		var theme_player: ThemePlayer = get_tree().current_scene.get_node_or_null("theme_player")
		if theme and theme_player:
			theme_player.stop_theme()
	queue_free()

##This method describes what happens when the enemy decays while possessed.
func _on_decay_timer_timeout() -> void:
	#lose 5% health 
	current_health -= int(max_health*0.05)
	if immortal and current_health <= 0: current_health = 1
	if current_health <= 0: _on_defeat()

##This method is repeatedly called to check the current effects and update their remaining time.
func _on_effect_timer_timeout() -> void:
	for effect in effects:
		effects[effect] -= 0.5
		if effects[effect] <= 0: effects.erase(effect)
	update_status_label()

##This method updates the status label according to any effects in the effects array.
func update_status_label() -> void:
	if effects:
		var first_effect: String = effects.keys()[0]
		$status_label.text = first_effect
		match first_effect:
			"stun": $status_label.self_modulate = Color.YELLOW
			"Downed": $status_label.self_modulate = Color.RED
			"slow": $status_label.self_modulate = Color.BLUE
	else:
		$status_label.text = ''

##This method adds a given effect with a duration to the effect array.
func _on_take_effect(effect: String, duration: float) -> void:
	effects[effect] = max(effects.get(effect,0),duration)
	update_status_label()

##This method aims the weapon.
func aim(direction: Vector2):
	if !attacking and not effects.has("stun"):
		if direction.x < 0: 
			$weapon.scale.y = -1
			$sprite.flip_h = false
		else: 
			$weapon.scale.y = 1
			$sprite.flip_h = true
		$weapon.rotation = direction.angle()

##This method describes what happens after the hesitation.
func _on_hesitation_timer_timeout() -> void:
	$exclamation.visible = false
	if state == "alive":
		_on_attack(Vector2.from_angle($weapon.rotation))

##This Method gets the remaining cooldown time/active time of an ability.
func get_ability_cooldown() -> float:
	if not $ability_active.is_stopped():
		return $ability_active.time_left/$ability_active.wait_time
	elif not $ability_cooldown.is_stopped():
		return 1-$ability_cooldown.time_left/$ability_cooldown.wait_time
	return 1

## This Method gets the remaining cooldown time of the attack.
func get_attack_cooldown() -> float:
	if not $attack_cooldown.is_stopped():
		return ($attack_cooldown.wait_time - $attack_cooldown.time_left)/$attack_cooldown.wait_time
	else:
		return 1

##This method is repeatedly called for the enemy to retarget to the closest opponent.
func _on_retarget_cooldown_timeout() -> void:
	var target_group: String = 'ally'
	if is_in_group('ally'): 
		target_group = 'enemy'

	target = null
	var best: float = INF
	for t: Node2D in get_tree().get_nodes_in_group(target_group):
		var distance: float = global_position.distance_to(t.global_position)
		if distance < best:
			if is_in_group('ally') and t.state != 'alive': continue
			best = distance
			target = t

## This method spawns a health pack at the enemy's location.
func spawn_health_pack() -> void:
	# Spawned more often on easy difficulty and less often on hard difficulty
	# Health pack only spawns if the enemy is possessable, no summoned or bosses
	if randf() <= health_pack_spawn_rate / difficulty:
		var health_pack = load("uid://slm6cejn2k5d").instantiate()
		health_pack.heal = 1
		health_pack.global_position = global_position
		get_tree().current_scene.call_deferred("add_child",health_pack)
		
##This method Spawns a particle at given position
func spawn_particle(particle : PackedScene, pos : Vector2, type : String) -> void:
	if Options.particle_toggled(type):
		var p : GPUParticles2D = particle.instantiate()
		p.global_position = pos
		p.restart()
		get_tree().current_scene.add_child(p)	
	
## This method spawns particles for when the enemy is hit
func spawn_hit_particle(pos : Vector2) -> void:
	if Options.particle_toggled("Blood"):
		$BloodParticle.global_position = pos
		$BloodParticle.restart()

##This method scales the enemy's stats according to difficulty.
func difficulty_scale() -> void:
	#changes some stats of the enemy to scale with difficulty
	difficulty = PlayerInfo.difficulty
	max_health *= difficulty
	current_health = max_health
	max_hesitation = max_hesitation / difficulty
	
	# Enemy speed capped at player speed
	speed = min(speed * difficulty, 400)
	# Increased score with difficulty
	score = round(difficulty * score)

##This method describes what happens when the enemy is defeated.
func _on_defeat() -> void:
	if not $ability_active.is_stopped():
		$ability_active.stop()
		_on_ability_active_timeout()
	if $ability_sfx.playing:
		$ability_sfx.stop()
		$ability_sfx.emit_signal("finished")

	get_tree().current_scene.increment_kills()
	$nav.avoidance_enabled = false
	if not possessable: queue_free()
	elif state == 'alive':
		get_tree().current_scene.add_score(score)
		
		state = 'dead'
		$possession_window.start()
		
		#set up and show the corpse timer bar
		$corpse_timer.max_value = $possession_window.wait_time
		$corpse_timer.value = $possession_window.wait_time
		$corpse_timer.show()
		
		#make intangible
		set_collision_layer_value(1,false)
		set_collision_layer_value(2,true)
		
		#make sprite transparent
		$sprite.self_modulate = Color(1,1,1,0.5)
		
		#clear other status effects
		effects.clear()
		
		#Add the Downed status effect
		_on_take_effect("Downed", 5)
		update_status_label()
		
		$death_sfx.play()
		
		Engine.time_scale = 0.1
		await get_tree().create_timer(0.08).timeout
		Engine.time_scale = 1
		spawn_health_pack()

	elif state == 'possessed':
		var theme_player: ThemePlayer = get_tree().current_scene.get_node_or_null("theme_player")
		if theme and theme_player:
			theme_player.stop_theme()
		#send signal to player that the possessed vessel has died.	
		get_tree().get_first_node_in_group('player').emit_signal('break_possession')
		queue_free()

##This method is repeatedly called to spawn in after-images of the enemy while they use their ability.
func _on_ability_visual_effect_timeout() -> void:
	if not $ability_active.is_stopped():
		var after_image: VisualEffect = load("res://ui/visual_effect.tscn").instantiate()
		after_image.global_position = $sprite.global_position
		after_image.texture = $sprite.texture
		after_image.scale = $sprite.scale
		after_image.flip_h = $sprite.flip_h
		after_image.expiry_time = 0.2
		after_image.self_modulate = Color(1,0.6,0.6,0.2)
		after_image.z_index = -1
		get_tree().current_scene.call_deferred("add_child", after_image)

func _on_nav_velocity_computed(safe_velocity: Vector2) -> void:
	if state != "alive" or "stun" in effects: return
	velocity = safe_velocity
	move_and_slide()
