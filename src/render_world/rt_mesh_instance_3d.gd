extends MeshInstance3D
class_name RTMeshInstance3D

func set_data(world_data: WorldData) -> void:
	if mesh is SphereMesh:
		set_sphere_data(world_data)
	else:
		push_warning("Unknown mesh kind: %s" % [mesh])


func set_sphere_data(world_data: WorldData) -> void:
	var kind = WorldData.ObjectKind.Sphere
	var object_index = world_data.spheres.size()
	
	var colour_index
	if world_data.visited_materials.has(mesh.material):
		colour_index = world_data.visited_materials.get(mesh.material)
	else:
		colour_index = world_data.colours.size()
		world_data.colours.push_back(mesh.material.albedo_color)
		world_data.emission_colours.push_back(mesh.material.emission)
		
		if mesh.material.emission_enabled:
			world_data.emission_strengths.push_back(mesh.material.emission_energy_multiplier)
		else:
			world_data.emission_strengths.push_back(0.0)
		
		world_data.visited_materials.set(mesh.material, colour_index)
	
	world_data.spheres.push_back(Vector4(global_position.x, global_position.y, global_position.z, mesh.radius))
	world_data.objects.push_back(Vector3i(kind, object_index, colour_index))
