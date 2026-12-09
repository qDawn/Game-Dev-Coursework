extends Sprite2D

class_name EnemySpawner

@export var enemy: Resource
@export var time_till_spawn: float = 0
@export var possessable: bool = true

signal spawn

func _ready() -> void:
	connect("spawn", _on_spawn)
	if time_till_spawn: $spawn_timer.start(time_till_spawn)
	
func _on_spawn() -> void:
	if not enemy: queue_free()
	var e: Enemy = enemy.instantiate()
	e.global_position = global_position
	get_tree().current_scene.call_deferred("add_child",e)
	e.possessable = possessable
	queue_free()
