extends MeshInstance3D
class_name RTMeshInstance3D

func set_data(world_data: WorldData) -> void:
	# Skip hidden objects
	#if not visible: return
	
	if mesh is SphereMesh:
		# Note: We could just use 'mesh' again inside the function
		# Doing this allows for type hints
		set_sphere_data(world_data, mesh)
	elif mesh is PlaneMesh:
		set_plane_data(world_data, mesh)
	else:
		push_warning("Unknown mesh kind: %s" % [mesh])


func set_plane_data(world_data: WorldData, data: PlaneMesh) -> void:
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Plane
	var object_index: int = world_data.planes.size()
	var material_index: int = set_material_data(world_data, data.material)
	var size: Vector2 = data.size
	var half_size: Vector2 = size / 2.0
	
	
	# Global position of bottom left
	var q: Vector3 = to_global(Vector3(-half_size.x, -half_size.y, 0.0))
	
	# TODO: Look into smarter ways for these next 2 directions
	# This works but idk if its ideal
	
	# Direction to bottom right
	var u: Vector3 = to_global(Vector3(+half_size.x, -half_size.y, 0.0)) - q
	
	# Direction to top left
	var v: Vector3 = to_global(Vector3(-half_size.x, +half_size.y, 0.0)) - q
	
	world_data.planes.push_back(q)
	world_data.planes.push_back(u)
	world_data.planes.push_back(v)
	world_data.objects.push_back(Vector3i(kind, object_index, material_index))


func set_sphere_data(world_data: WorldData, data: SphereMesh) -> void:
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Sphere
	var object_index: int = world_data.spheres.size()
	var material_index: int = set_material_data(world_data, data.material)
	
	world_data.spheres.push_back(Vector4(global_position.x, global_position.y, global_position.z, data.radius))
	world_data.objects.push_back(Vector3i(kind, object_index, material_index))


func set_material_data(world_data: WorldData, material: StandardMaterial3D) -> int:
	var material_index
	if world_data.visited_materials.has(material):
		material_index = world_data.visited_materials.get(material)
	else:
		material_index = world_data.colours.size()
		world_data.colours.push_back(material.albedo_color)
		world_data.emission_colours.push_back(material.emission)
		
		if mesh.material.emission_enabled:
			world_data.emission_strengths.push_back(material.emission_energy_multiplier)
		else:
			world_data.emission_strengths.push_back(0.0)
		
		world_data.visited_materials.set(material, material_index)
	return material_index
