extends Sprite2D

class_name EnemySpawner

@export var enemy: Resource
@export var time_till_spawn: float = 3
@export var possessable: bool = true

signal spawn

func _ready() -> void:
	connect("spawn", _on_spawn)
	
func _on_spawn() -> void:
	if not enemy: queue_free()
	var e: Enemy = enemy.instantiate()
	e.global_position = global_position
	PlayerInfo.mark_enemy_seen(e.scene_file_path.get_file().get_basename()) #Get just the enemy name from tscn file name
	get_tree().current_scene.call_deferred("add_child",e)
	e.difficulty_scale()
	e.possessable = possessable
	queue_free()
