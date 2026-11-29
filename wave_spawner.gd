extends Timer

#bosses
const bosses: Array[Resource] = [preload("res://enemies/bosses/summoner_boss.tscn"), preload("uid://wkxmxu5x27w3"), preload("uid://cpl57oxxurp1r")]

#shooters
const BASIC_SHOOTER = preload("uid://bno1bbsktwtt8")
const SPREAD_SHOOTER = preload("uid://4bjlne2f0iwv")
const SNIPER_SHOOTER = preload("uid://cjii0aebj2eeo")
const BURST_SHOOTER = preload("uid://cwjgu1eo76ek0")
const SMITE_SHOOTER = preload("uid://bj6iw06pnx22b")
const LAZER_ENEMY = preload("uid://cnrhv5s1314sc")
const AOE_DOT_SHOOTER = preload("uid://cgeglg8plfcut")
const BOMBER = preload("uid://c2n7pwbombth1")

const PALADIN_ENEMY = preload("uid://dkfo4df0de0hj")
const SPIKE_ENEMY = preload("uid://d2mkh4wjcesqf")
const MAGE_ENEMY = preload("uid://g6vf8ke8ux8y")

const BOULDER_ENEMY = preload("uid://dn5bowlerscen")
#melee
const JUMP_MELEE = preload("uid://bn26uw2a530px")
const KATANA_ENEMY = preload("uid://bcbyxbm1txx8i")
const HAMMER_ENEMY = preload("uid://cps8a5ofc76u7")
const REFLECT_ENEMY = preload("uid://cie7la3cjm2ma")
const SUICIDE_BOMBER = preload("uid://darqnheyb4cf")
const CLONE_ENEMY = preload("uid://cvwu0iar6767i")
#const LANCE_ENEMY = preload("uid://bcdpacwxtejuo") removed indefinitely


const enemies: Array[Dictionary] = [{"resource": BASIC_SHOOTER, "weight": 1},
									{"resource": SPREAD_SHOOTER, "weight": 1},
									{"resource": SNIPER_SHOOTER, "weight": 1},
									{"resource": SMITE_SHOOTER, "weight": 1},
									{"resource": BURST_SHOOTER, "weight": 1},
									{"resource": KATANA_ENEMY, "weight": 1},
									{"resource": HAMMER_ENEMY, "weight": 1},
									{"resource": LAZER_ENEMY, "weight": 1},
									{"resource": AOE_DOT_SHOOTER, "weight": 1},
									{"resource": BOMBER, "weight": 1},
									{"resource": SUICIDE_BOMBER, "weight": 1},
									{"resource": REFLECT_ENEMY, "weight": 1},
									{"resource": JUMP_MELEE, "weight": 1},
									{"resource": SPIKE_ENEMY, "weight": 1},
									{"resource": BOULDER_ENEMY, "weight": 1},
									{"resource": CLONE_ENEMY, "weight": 1},
									{"resource": PALADIN_ENEMY, "weight": 1},
									{"resource": MAGE_ENEMY, "weight": 1}]

									
#for testing purposes
const enemies1 :Array[Dictionary] = [{"resource": SPIKE_ENEMY, "weight": 1},
									{"resource": BASIC_SHOOTER, "weight": 1},
									]
#Restricts certain enemies in earlier waves by limiting the weight an enemy can have
var max_enemy_weight_wave_ratio : float = 0.3

# Distance from player to enemy
var min_enemy_spawn_distance : int = 500
var max_enemy_spawn_distance  : int= 1000

var rng : RandomNumberGenerator = RandomNumberGenerator.new()

var boss: bool = false

const WAVES: Array[Dictionary] = [
	{"enemies": [{"scene": BASIC_SHOOTER, "count": 3}, {"scene": KATANA_ENEMY, "count": 1}]},
	{"enemies": [{"scene": SPREAD_SHOOTER, "count": 2}, {"scene": KATANA_ENEMY, "count": 2}, {"scene": SUICIDE_BOMBER, "count": 1}]},
	{"enemies": [{"scene": MAGE_ENEMY, "count": 1}, {"scene": SPIKE_ENEMY, "count": 2}, {"scene": BURST_SHOOTER, "count": 2}, {"scene": JUMP_MELEE, "count": 1}]},
	{"enemies": [{"scene": MAGE_ENEMY, "count": 2}, {"scene": HAMMER_ENEMY, "count": 1}, {"scene": SNIPER_SHOOTER, "count": 1}, {"scene": SUICIDE_BOMBER, "count": 2}, {"scene": BOULDER_ENEMY, "count": 1}]},
]
const BOSS_EVERY: int = 5

var first_wave_delay: float = 5
var intermission_time: float = 5
var wave_time_limit: float = 45
var boss_prep_time: float = 12
var after_boss_time: float = 10

const WAVE_START_LINES: Array[String] = ["THEY ARE COMING", "DO NOT LOOK AWAY", "SOMETHING STIRS IN THE DARK", "THE DARK IS HUNGRY", "NO ONE IS COMING TO HELP", "THEY CAN SMELL YOU"]
const BOSS_PREP_LINES: Array[Dictionary] = [
	{"at": 999.0, "title": "IMMINENT DANGER", "subtitle": "the dead will not help you now"},
	{"at": 8.0, "title": "SOMETHING VAST STIRS BELOW", "subtitle": "the floor trembles"},
	{"at": 4.5, "title": "IT IS COMING", "subtitle": ""},
	{"at": 1.8, "title": "PREPARE YOURSELF", "subtitle": ""},
]

enum Stage { INTERMISSION, ACTIVE, WAIT_CLEAR, BOSS_PREP, BOSS }
var stage: Stage = Stage.INTERMISSION
var status_text: String = ""
var prep_lines_shown: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	one_shot = true
	PlayerInfo.possession_locked = false
	#3 second buffer before starting to spawn
	_begin_intermission(first_wave_delay)
	for x in range(10):
		spawn_enemy(SUICIDE_BOMBER)

func _exit_tree() -> void:
	PlayerInfo.possession_locked = false

func _process(_delta: float) -> void:
	match stage:
		Stage.INTERMISSION:
			status_text = "Wave %d begins in %d" % [PlayerInfo.wave, ceili(time_left)]
		Stage.ACTIVE:
			status_text = "Clear the wave! (%d)" % ceili(time_left)
			if alive_enemy_count() == 0:
				_finish_wave(true)
		Stage.WAIT_CLEAR:
			status_text = "Kill every last enemy... something is watching"
			if alive_enemy_count() == 0:
				_begin_boss_prep()
		Stage.BOSS_PREP:
			status_text = "THE BOSS ARRIVES IN %d" % ceili(time_left)
			while prep_lines_shown < BOSS_PREP_LINES.size() and time_left <= BOSS_PREP_LINES[prep_lines_shown]["at"]:
				var line: Dictionary = BOSS_PREP_LINES[prep_lines_shown]
				show_warning(line["title"], line["subtitle"], 3.0)
				prep_lines_shown += 1
		Stage.BOSS:
			status_text = ""
			if not get_tree().get_first_node_in_group("boss"):
				_boss_defeated()

func alive_enemy_count() -> int:
	return get_tree().get_nodes_in_group("enemy").filter(func(e: Enemy): return e.state == "alive" and not e.is_in_group("boss")).size()

func is_boss_wave(wave: int) -> bool:
	return wave % BOSS_EVERY == 0

func show_warning(title: String, subtitle: String = "", duration: float = 3.0) -> void:
	var hud: Node = get_tree().get_first_node_in_group("hud")
	if hud: hud.show_warning(title, subtitle, duration)

##Method for determining what types of enemies to spawn
func generate_enemies() -> void:
	var max_weight : int = 3 + int(PlayerInfo.wave/2.0)
	var total_weight : int = 0
	while total_weight < max_weight:
		# gets a random key from enemies
		var random_enemy: Dictionary = enemies.pick_random()
		var weight : int = random_enemy["weight"]
		if weight + total_weight > max_weight: continue
		total_weight += weight
		spawn_enemy(random_enemy["resource"])

#method for spawning enemies
func spawn_enemy(enemy_resource : Resource) -> void:
	var enemy: Enemy = enemy_resource.instantiate()
	PlayerInfo.mark_enemy_seen(enemy.scene_file_path.get_file().get_basename()) #Get just the enemy name from tscn file name
	enemy.global_position = get_valid_enemy_spawn_position()
	add_child(enemy)
	enemy.difficulty_scale()
	
##method for getting a valid coord to spawn an enemy
func get_valid_enemy_spawn_position() -> Vector2:
	var player_position : Vector2 = get_parent().get_node("Player").global_position
	var enemy_position :Vector2 = player_position
	var distance : float = enemy_position.distance_to(player_position)
	
	var attempts : int = 0
	while attempts < 200 and (distance < min_enemy_spawn_distance or distance > max_enemy_spawn_distance or enemy_position.y <= -600 or enemy_position.y >= 640 or enemy_position.x <= -1520 or enemy_position.x >= 1950):
		attempts += 1
		enemy_position = player_position
		enemy_position.x +=  rng.randi_range(0, max_enemy_spawn_distance) - max_enemy_spawn_distance / 2.0
		enemy_position.y += rng.randi_range(0, max_enemy_spawn_distance) - max_enemy_spawn_distance / 2.0
		distance = enemy_position.distance_to(player_position)

	if attempts >= 200:
		return Vector2(240, 40)
	return enemy_position
	
func _on_timeout() -> void:
	match stage:
		Stage.INTERMISSION: _start_wave()
		Stage.ACTIVE: _finish_wave(false)
		Stage.BOSS_PREP: _spawn_boss()

func _begin_intermission(duration: float) -> void:
	stage = Stage.INTERMISSION
	start(duration)

func _start_wave() -> void:
	stage = Stage.ACTIVE
	start(wave_time_limit)
	show_warning("WAVE %d" % PlayerInfo.wave, WAVE_START_LINES.pick_random(), 3.0)
	if PlayerInfo.wave <= WAVES.size():
		for entry in WAVES[PlayerInfo.wave - 1]["enemies"]:
			for i in maxi(1, roundi(entry["count"] * PlayerInfo.difficulty)):
				spawn_enemy(entry["scene"])
	else:
		generate_enemies()

func _finish_wave(cleared: bool) -> void:
	if cleared: PlayerInfo.add_score(50 * PlayerInfo.wave)
	PlayerInfo.wave += 1
	if is_boss_wave(PlayerInfo.wave):
		stage = Stage.WAIT_CLEAR
		stop()
		if alive_enemy_count() == 0: _begin_boss_prep()
	else:
		_begin_intermission(intermission_time)

func _begin_boss_prep() -> void:
	stage = Stage.BOSS_PREP
	PlayerInfo.possession_locked = true
	var host: Enemy = PlayerInfo.possession_target
	if host:
		host.emit_signal("take_damage", host.max_health)
		if is_instance_valid(host) and host.state == 'possessed':
			get_tree().get_first_node_in_group("player").emit_signal("cancel_possession")
			host.queue_free()
	prep_lines_shown = 0
	start(boss_prep_time)

func _spawn_boss() -> void:
	#spawn a boss
	var boss_scene: Resource = bosses[(PlayerInfo.wave / BOSS_EVERY - 1) % bosses.size()]
	var boss_enemy: Enemy = boss_scene.instantiate()
	PlayerInfo.mark_enemy_seen(boss_enemy.scene_file_path.get_file().get_basename())
	if boss_enemy.has_method("get_spawn_position"):
		boss_enemy.global_position = boss_enemy.get_spawn_position()
	else:
		boss_enemy.global_position = get_valid_enemy_spawn_position()
	add_child(boss_enemy)
	stage = Stage.BOSS
	PlayerInfo.possession_locked = false
	stop()
	show_warning("THE BOSS AWAKENS", "", 3.0)

func _boss_defeated() -> void:
	PlayerInfo.wave += 1
	_begin_intermission(after_boss_time)
