extends "res://enemies/superclasses/enemy.gd"


func _ready() -> void:
	super()
	max_health = max(400 * difficulty, 350)
	current_health = max_health
	speed = 0
	min_range = 0
	attack_range = 0
	attack_cooldown = 2
	damage = 0
	possessable = false
	score = 800
	
func _process(_delta: float) -> void:
	pass
	
func _physics_process(_delta: float) -> void:
	pass

func _on_take_damage(d: float, _pos : Vector2 = global_position) -> void:
	self.current_health -= d
	if self.current_health < 0:
		#Force the player out of possession- the hero's party is going to be deleted.
		if get_tree().current_scene.get_node('Player').possession_target:
			get_tree().current_scene.get_node('Player').emit_signal("cancel_possession")
		get_tree().current_scene.add_score(score)
		queue_free()

func _on_heal(h: float) -> void:
	self.current_health = min(current_health+h/2,max_health)
