extends "res://enemies/superclasses/enemy.gd"


func _ready() -> void:
	super()
	max_health = 500
	current_health = 500
	speed = 0
	min_range = 0
	attack_range = 0
	attack_cooldown = 2
	damage = 0
	possessable = false
	
func _process(_delta: float) -> void:
	pass
	
func _physics_process(_delta: float) -> void:
	pass

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	self.current_health -= d
	spawn_hit_particle(pos)
	if self.current_health < 0:
		if is_inside_tree() and get_tree().current_scene.get_node('Player').possession_target:
			get_tree().current_scene.get_node('Player').possession_target.emit_signal("cancel_possession")
		queue_free()

func _on_heal(h: float) -> void:
	self.current_health = min(current_health+h/2,max_health)
