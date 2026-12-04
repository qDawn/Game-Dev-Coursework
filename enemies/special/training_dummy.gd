extends "res://enemies/superclasses/enemy.gd"

func _ready() -> void:
	super()
	speed = 0
	immortal = true
	remove_from_group("enemy")
	add_to_group("ally")

func _process(_delta: float) -> void:
	pass

func _on_take_damage(d: float, pos : Vector2 = global_position) -> void:
	super(d, pos)
	print("hm")
