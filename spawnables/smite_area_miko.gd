extends "res://spawnables/smite_area.gd"


func _ready() -> void:
	super()
	$PaperDollParticle.set_sphere_radius($CollisionShape2D.shape.radius)
	$PaperDollParticle.amount = floor($CollisionShape2D.shape.radius / 5)
