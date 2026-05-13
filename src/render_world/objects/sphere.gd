extends MeshInstance3D
class_name MeshInstance3DRT

func set_data(world_data: WorldData) -> void:
	world_data.object_count += 1
	
	if mesh is SphereMesh:
		world_data.spheres.push_back(Vector4(global_position.x, global_position.y, global_position.z, mesh.radius))
