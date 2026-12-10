extends Area2D

class_name BasicBullet
@export var break_particle : PackedScene
var speed: float = 150
var direction : Vector2
var damage: float = 1
var effects: Dictionary[String,float] = {}
var splitting: bool = false
var attacking_group: String = "ally"
var piercing: int = 1
var pierce_count: int = 0
var expiry_time : float = 3.0

signal add_effect

func _ready() -> void:
	connect("add_effect",_on_add_effect)
	$expiry_timer.start(expiry_time)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	global_position += speed * delta * direction
	
func _on_expiry_timer_timeout() -> void:
	spawn_break_particle()
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group(attacking_group):
		#Player cannot be affected by effects
		if !body.is_in_group("player"):
			for effect in effects: 
				body.emit_signal("take_effect", effect, effects[effect])
		pierce_count += 1
		#If not available to pierce more, remove the bullet
		if pierce_count == piercing:
			_on_expiry_timer_timeout()
		body.emit_signal('take_damage',damage, global_position)
	elif not body.is_in_group("enemy") and not body.is_in_group("ally"):
		_on_expiry_timer_timeout()

func _on_add_effect(effect_name: String, duration: float) -> void:
	effects[effect_name] = duration

##Bullet breaking particles are spawned
func spawn_break_particle() -> void:
	if break_particle and Options.particle_toggled("Impact"):
		var p : GPUParticles2D = break_particle.instantiate()
		p.global_position = global_position
		p.restart()
		get_tree().current_scene.add_child(p)
