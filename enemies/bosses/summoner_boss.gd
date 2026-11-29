extends "res://enemies/superclasses/enemy.gd"

const ARENA: Rect2 = Rect2(-1520, -640, 3520, 1360)
const SPAWN_POSITION: Vector2 = Vector2(240, -480)
const SHIELD_COLOR: Color = Color(0.55, 0.75, 1.0)

signal shield_changed(is_up: bool)
signal segment_started(index: int)

var segments: int = 3
var segment: int = 0
var invulnerable: bool = false
var shield_radius: float = 110
var status_text: String = ""


const SPAWN_WARNING = preload("res://spawnables/spawn_warning.gd")
const BASIC_BULLET = preload("uid://mq4hucp4nyfe")

const MAGE_ENEMY = preload("res://enemies/special/mage_enemy.tscn")
const KATANA_ENEMY = preload("res://enemies/melee/katana_enemy.tscn")
const SPIKE_ENEMY = preload("res://enemies/melee/spike_enemy.tscn")
const BURST_SHOOTER = preload("res://enemies/ranged/shooters/burst_shooter.tscn")
const SUICIDE_BOMBER = preload("res://enemies/special/suicide_bomber.tscn")
const JUMP_MELEE = preload("res://enemies/melee/jump_melee.tscn")


var rounds: Array = [
	[{"scene": MAGE_ENEMY, "count": 2}, {"scene": KATANA_ENEMY, "count": 2}],
	[{"scene": SPIKE_ENEMY, "count": 3}, {"scene": BURST_SHOOTER, "count": 2}],
	[{"scene": SUICIDE_BOMBER, "count": 3}, {"scene": MAGE_ENEMY, "count": 2}, {"scene": JUMP_MELEE, "count": 1}],
]

var spirals: Array = [
	{"arms": 2, "fire_interval": 0.16, "turn_speed": 1.1, "bullet_speed": 190},
	{"arms": 3, "fire_interval": 0.14, "turn_speed": -1.4, "bullet_speed": 210},
	{"arms": 4, "fire_interval": 0.12, "turn_speed": 1.7, "bullet_speed": 230},
]
var bullet_damage: float = 10
var telegraph_time: float = 2.5
var min_spawn_distance_from_player: float = 350
var minions_possessable: bool = false

var round_minions: Array[Node2D] = []
var round_active: bool = false
var spiraling: bool = false
var spiral_angle: float = 0
var fire_clock: float = 0

var block_flash: float = 0
var block_label_cooldown: float = 0
var pulse_time: float = 0

func _ready() -> void:
	super()
	add_to_group("boss")
	possessable = false
	speed = 0
	min_range = 0
	attack_range = 0
	damage = 0
	difficulty = PlayerInfo.difficulty
	max_health = 450 * difficulty
	current_health = max_health
	score = 2000
	$weapon.hide()
	_begin_fight.call_deferred()

func get_spawn_position() -> Vector2:
	return SPAWN_POSITION

func _begin_fight() -> void:
	_start_segment(0)

func _start_segment(index: int) -> void:
	segment = index
	segment_started.emit(index)
	raise_shield()

func raise_shield() -> void:
	invulnerable = true
	$sprite.modulate = Color(0.7, 0.82, 1.0)
	shield_changed.emit(true)
	queue_redraw()
	_on_shield_raised(segment)

func break_shield() -> void:
	invulnerable = false
	$sprite.modulate = Color.WHITE
	shield_changed.emit(false)
	queue_redraw()
	_on_shield_broken(segment)

func _on_shield_raised(index: int) -> void:
	spiraling = false
	round_active = false
	get_tree().call_group("boss_bullet", "queue_free")
	_begin_round(index)

func _on_shield_broken(index: int) -> void:
	status_text = "SHIELD DOWN - ATTACK!"
	hud_warning("THE SHIELD SHATTERS", "strike now", 2.0)
	spiraling = true
	fire_clock = 0

func _on_defeated() -> void:
	get_tree().call_group("boss_bullet", "queue_free")
	hud_warning("THE BOSS HAS FALLEN", "", 3.0)

func _exit_tree() -> void:
	for minion in round_minions:
		if is_instance_valid(minion): minion.queue_free()
	round_minions.clear()

func _shield_links() -> Array[Node2D]:
	var links: Array[Node2D] = []
	for minion in round_minions:
		if is_instance_valid(minion) and minion.state == 'alive': links.append(minion)
	return links

func _physics_process(delta: float) -> void:
	if state != 'alive': return
	if round_active:
		var left: int = _shield_links().size()
		status_text = "SHIELD UP - %d minion%s left" % [left, "" if left == 1 else "s"]
		if left == 0:
			round_active = false
			break_shield()
	elif spiraling:
		_fire_spiral(delta)

func _begin_round(index: int) -> void:
	var round_def: Array = rounds[mini(index, rounds.size() - 1)]
	var plan: Array[Dictionary] = []
	var total: int = 0
	for entry in round_def: total += _scaled(entry["count"])
	var points: Array[Vector2] = _pick_spawn_points(total)
	var n: int = 0
	for entry in round_def:
		for i in _scaled(entry["count"]):
			plan.append({"scene": entry["scene"], "position": points[n]})
			n += 1
	for item in plan:
		var warning: Node2D = SPAWN_WARNING.new()
		warning.duration = telegraph_time
		get_parent().add_child(warning)
		warning.global_position = item["position"]
	status_text = "SHIELD UP - minions incoming!"
	hud_warning("MINIONS INCOMING", "the circles mark where they will appear", telegraph_time + 0.5)
	await get_tree().create_timer(telegraph_time).timeout
	if state != 'alive' or not invulnerable: return
	round_minions.clear()
	for item in plan: _spawn_minion(item["scene"], item["position"])
	round_active = true

func _scaled(count: int) -> int:
	return maxi(1, roundi(count * difficulty))

func _spawn_minion(scene: PackedScene, position: Vector2) -> void:
	var minion: Node2D = scene.instantiate()
	minion.global_position = position
	minion.possessable = minions_possessable
	PlayerInfo.mark_enemy_seen(minion.scene_file_path.get_file().get_basename())
	get_parent().add_child(minion)
	minion.difficulty_scale()
	round_minions.append(minion)

func _pick_spawn_points(count: int) -> Array[Vector2]:
	var points: Array[Vector2] = []
	var player: Node2D = get_tree().get_first_node_in_group("player")
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var area: Rect2 = ARENA.grow(-160)
	for i in count:
		var chosen: Vector2 = Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		for attempt in 60:
			var p := Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
			if p.distance_to(global_position) < 250: continue
			if player and p.distance_to(player.global_position) < min_spawn_distance_from_player: continue
			if points.any(func(q: Vector2): return q.distance_to(p) < 150): continue
			var query := PhysicsPointQueryParameters2D.new()
			query.position = p
			query.collision_mask = 128
			if not space.intersect_point(query, 1).is_empty(): continue
			chosen = p
			break
		points.append(chosen)
	return points

func _fire_spiral(delta: float) -> void:
	var config: Dictionary = spirals[mini(segment, spirals.size() - 1)]
	spiral_angle += config["turn_speed"] * delta
	fire_clock += delta
	while fire_clock >= config["fire_interval"]:
		fire_clock -= config["fire_interval"]
		for arm in config["arms"]:
			var direction: Vector2 = Vector2.from_angle(spiral_angle + arm * TAU / config["arms"])
			_shoot(direction, config["bullet_speed"] * difficulty)

func _shoot(direction: Vector2, bullet_speed: float) -> void:
	var bullet = BASIC_BULLET.instantiate()
	bullet.expiry_time = 8
	bullet.global_position = global_position
	bullet.direction = direction
	bullet.damage = bullet_damage
	bullet.speed = bullet_speed
	bullet.attacking_group = "ally"
	bullet.add_to_group("boss_bullet")
	get_tree().current_scene.add_child(bullet)

func _on_take_damage(d: float) -> void:
	if state != 'alive': return
	if invulnerable:
		_show_blocked()
		return
	var segment_floor: float = max_health * float(segments - segment - 1) / segments
	d = minf(d, current_health - segment_floor)
	if d <= 0: return
	super(d)
	if state == 'dead':
		_on_defeated()
	elif segment < segments - 1 and current_health <= segment_floor + 0.001:
		_start_segment(segment + 1)

func _show_blocked() -> void:
	block_flash = 1.0
	if block_label_cooldown > 0: return
	block_label_cooldown = 0.35
	var label: Label = preload("res://ui/damage_ui.tscn").instantiate()
	label.text = "BLOCKED"
	label.global_position = global_position + Vector2(randf_range(-60, 20), -shield_radius)
	label.add_theme_color_override("font_color", SHIELD_COLOR)
	get_tree().root.add_child(label)

func hud_warning(title: String, subtitle: String = "", duration: float = 3.0) -> void:
	var hud: Node = get_tree().get_first_node_in_group("hud")
	if hud: hud.show_warning(title, subtitle, duration)

func _process(delta: float) -> void:
	block_label_cooldown = maxf(0.0, block_label_cooldown - delta)
	block_flash = maxf(0.0, block_flash - delta * 3.0)
	pulse_time += delta
	if invulnerable or block_flash > 0: queue_redraw()

func _draw() -> void:
	if not invulnerable: return
	var radius: float = shield_radius * (1.0 + 0.03 * sin(pulse_time * 4.0))
	draw_circle(Vector2.ZERO, radius, Color(SHIELD_COLOR, 0.10 + 0.35 * block_flash))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, Color(SHIELD_COLOR, 0.85), 4.0)
	for i in 6:
		var start: float = pulse_time * 1.2 + i * TAU / 6.0
		draw_arc(Vector2.ZERO, radius + 12, start, start + 0.55, 12, Color(1, 1, 1, 0.9), 3.0)
	for link in _shield_links():
		if is_instance_valid(link):
			draw_line(Vector2.ZERO, to_local(link.global_position), Color(SHIELD_COLOR, 0.35), 2.0)

func _on_take_effect(_effect: String, _duration: float) -> void:
	pass

func _on_heal(_h: float) -> void:
	pass

func _on_possession() -> void:
	pass

func _on_attack(_direction: Vector2) -> bool:
	return false

func _on_ability() -> bool:
	return false
