extends GPUParticles2D


func set_sphere_radius(radius : float) -> void:
	var mat : ParticleProcessMaterial = process_material
	if mat:
		mat.emission_sphere_radius = radius
