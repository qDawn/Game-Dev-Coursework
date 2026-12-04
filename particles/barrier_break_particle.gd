extends GPUParticles2D

func set_inner_radius(radius : float) -> void:
	var mat : ParticleProcessMaterial = process_material
	if mat:
		mat.emission_ring_inner_radius = radius
		
func set_outer_radius(radius : float) -> void:
	var mat : ParticleProcessMaterial = process_material
	if mat:
		mat.emission_ring_radius = radius
