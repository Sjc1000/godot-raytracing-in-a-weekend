extends MeshInstance3D
class_name RTMeshInstance3D

func set_data(world_data: WorldData) -> void:
	world_data.object_count += 1
	
	if mesh is SphereMesh:
		world_data.spheres.push_back(Vector4(global_position.x, global_position.y, global_position.z, mesh.radius))
	else:
		push_warning("Unknown mesh kind: %s" % [mesh])
