extends "res://enemies/superclasses/enemy.gd"

const EXPLOSION_PARTICLE = preload("uid://r8tbki02yhy")
##how close to the player it needs to be to begin explosion timer
var trigger_range: float = 90
##seconds it takes to explode once triggered
var fuse_time: float = 0.6
##radius of the explosion
var blast_radius: float = 120
var exploded : bool = false


func _ready() -> void:
	super()
	max_health = 20
	current_health = 20
	speed = 220
	min_range = 0
	damage = 10
	possessable = false
	$explosion_area/CollisionShape2D.shape.radius = blast_radius

func _process(delta: float) -> void:
	super(delta)
	if state == 'alive' and target and $fuse_timer.is_stopped() and not effects.has("stun"):
		if global_position.distance_to(target.global_position) <= trigger_range:
			_start_fuse()
	if not $fuse_timer.is_stopped():
		queue_redraw()

func _physics_process(_delta: float) -> void:
	if $fuse_timer.is_stopped() and target:
		var direction: Vector2 = global_position.direction_to(target.global_position)
		velocity = direction*speed
		move_and_slide()

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	if !exploded and current_health - d <=0:
		exploded = true
		_explode()
	else:
		super(d, pos)

func _start_fuse() -> void:
	$fuse_timer.start(fuse_time)
	var tween_flash: Tween = create_tween().set_loops()
	tween_flash.tween_property($sprite, "self_modulate", Color(1, 0.3, 0.3), 0.1)
	tween_flash.tween_property($sprite, "self_modulate", Color(1, 1, 1), 0.1)
	$bomb_timer_sfx.play()

func _draw() -> void:
	if $fuse_timer.is_stopped(): return
	var progress: float = 1.0 - $fuse_timer.time_left / fuse_time
	draw_circle(Vector2.ZERO, blast_radius, Color(1, 0.2, 0.1, 0.1 + 0.25 * progress))
	draw_arc(Vector2.ZERO, blast_radius, 0, TAU, 48, Color(1, 0.3, 0.1, 0.8), 2.0)

func _explode() -> void:
	_spawn_blast_effect()
	var entities: Array[Node2D] = $explosion_area.get_overlapping_bodies()
	for entity in entities:
		if entity.has_signal("take_damage") and entity != self:
			entity.emit_signal("take_damage", damage)
			
	var player: AudioStreamPlayer = AudioStreamPlayer.new()
	player.bus = &"sfx"
	player.stream = load("res://assets/sounds/sfx/explosion.ogg")
	player.finished.connect(player.queue_free)
	get_tree().current_scene.add_child(player)
	player.play()
	get_tree().current_scene.add_score(score)
	queue_free()

func _spawn_blast_effect() -> void:
	var points: PackedVector2Array = []
	for i in 32:
		points.append(Vector2.from_angle(TAU * i / 32.0) * blast_radius)
	var flash := Polygon2D.new()
	flash.polygon = points
	flash.color = Color(1, 0.5, 0.1, 0.7)
	get_tree().current_scene.add_child(flash)
	flash.global_position = global_position
	var tween_fade: Tween = flash.create_tween()
	tween_fade.tween_property(flash, "modulate:a", 0.0, 0.3)
	tween_fade.tween_callback(flash.queue_free)
	
	spawn_particle(EXPLOSION_PARTICLE, global_position, "Explosion")

func _on_natural_timer_timeout() -> void:
	emit_signal("take_damage",self.max_health*0.1)
