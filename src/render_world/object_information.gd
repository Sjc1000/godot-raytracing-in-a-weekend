extends Node
class_name ObjectUniforms


@export_flags_3d_render var object_mask: int = 1

@onready var color_rect: ColorRect = %RenderTarget
@onready var shader: ShaderMaterial = %RenderTarget.material



func load_world(anchor: Node3D):
	var world := get_world_data(anchor)
	#print(world)
	shader.set_shader_parameter("object_count", world.objects.size())
	shader.set_shader_parameter("objects", world.objects)
	shader.set_shader_parameter("data", world.data)
	shader.set_shader_parameter("aabbs", world.aabbs)
	
	shader.set_shader_parameter("sky_bottom_colour", world.sky_bottom_colour)
	shader.set_shader_parameter("sky_top_colour", world.sky_top_colour)
	shader.set_shader_parameter("sky_energy", world.sky_energy)
	
	shader.set_shader_parameter("colours", world.colours)
	shader.set_shader_parameter("emission_colours", world.emission_colours)
	shader.set_shader_parameter("emission_strengths", world.emission_strengths)
	shader.set_shader_parameter("percent_specular", world.percent_specular)
	shader.set_shader_parameter("roughness", world.roughness)
	shader.set_shader_parameter("textures", world.textures)


func get_world_data(anchor: Node3D) -> WorldData:
	var world := WorldData.new()
	walk_world_recursive(world, anchor)
	return world

func walk_world_recursive(world: WorldData, node: Node3D) -> void:
	for obj in node.get_children():
		if obj is MeshInstance3D:
			set_object_uniform(world, obj)
		
		if obj is WorldEnvironment:
			set_sky(world, obj)
		
		if obj is Node3D:
			walk_world_recursive(world, obj)

func set_sky(world: WorldData, environment: WorldEnvironment) -> void:
	var sky: Sky = environment.environment.sky
	var sky_material: ProceduralSkyMaterial = sky.sky_material
	world.sky_energy = sky_material.energy_multiplier
	world.sky_bottom_colour = sky_material.ground_bottom_color
	world.sky_top_colour = sky_material.sky_top_color


func set_object_uniform(world: WorldData, instance: MeshInstance3D):
	if not instance.visible or (object_mask & instance.layers == 0):
		return
	
	var mesh := instance.mesh
	if mesh is SphereMesh:
		set_sphere_data(world, instance, mesh)
	elif mesh is RaytraceRing:
		set_ring_data(world, instance, mesh)
	elif mesh is PlaneMesh:
		set_plane_data(world, instance, mesh)
	elif mesh is BoxMesh:
		set_box_data(world, instance, mesh)
	elif mesh is Mesh:
		set_triangle_data(world, instance, mesh)
	else:
		push_warning("Unsupported mesh type: ", mesh)


func set_ring_data(world: WorldData, instance: MeshInstance3D, data: RaytraceRing) -> void:
	set_bounding_box_data(world, instance, 1)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Ring
	var object_index: int = world.data_size
	var size: Vector2 = data.size
	var half_size: Vector2 = size / 2.0
	var mat := get_material(instance.material_override, data.surface_get_material(0))
	
	# WARNING: Currently only 'Face Z' orientation works.
	# TODO: Support different orientation options.
	
	# Global position of bottom left
	var q: Vector3 = instance.to_global(Vector3(-half_size.x, -half_size.y, 0.0))
	
	# TODO: Look into smarter ways for these next 2 directions
	# This works but idk if its ideal
	
	# Direction to bottom right
	var u: Vector3 = instance.to_global(Vector3(+half_size.x, -half_size.y, 0.0)) - q
	
	# Direction to top left
	var v: Vector3 = instance.to_global(Vector3(-half_size.x, +half_size.y, 0.0)) - q
	world.pack_float(data.inner)
	world.pack_float(data.outter)
	world.pack_vec3(q)
	world.pack_vec3(u)
	world.pack_vec3(v)
	set_object_data(world, kind, object_index, 1, mat)

func set_triangle_data(world: WorldData, instance: MeshInstance3D, data: Mesh) -> void:
	set_bounding_box_data(world, instance, 1)
	var kind := WorldData.ObjectKind.TriangleList
	var object_index := world.data_size
	var faces := data.get_faces()
	var data_count := 0
	
	#for i in faces.size() / 3:
	var size := faces.size()
	var i := 0
	
	while i < size:
		var q := instance.to_global(faces[i])
		var u := instance.to_global(faces[i + 1]) - q
		var v := instance.to_global(faces[i + 2]) - q
		world.pack_vec3(q)
		world.pack_vec3(u)
		world.pack_vec3(v)
		data_count += 1
		i += 3

	var mat := get_material(instance.material_override, data.surface_get_material(0))
	set_object_data(world, kind, object_index, data_count, mat)

func set_bounding_box_data(world: WorldData, instance: VisualInstance3D, children_size: int) -> void:
	var global_box: AABB = instance.global_transform * instance.get_aabb()
	var a := global_box.position
	var b := global_box.end
	var x_min;
	var x_max;
	var y_min;
	var y_max;
	var z_min;
	var z_max;
	
	if (a.x <= b.x):
		x_min = a.x
		x_max = b.x
	else:
		x_min = b.x
		x_max = a.x
	
	if (a.y <= b.y):
		y_min = a.y
		y_max = b.y
	else:
		y_min = b.y
		y_max = a.y
	
	if (a.z <= b.z):
		z_min = a.z
		z_max = b.z
	else:
		z_min = b.z
		z_max = a.z
	
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.BoundingBox
	var object_index: int = world.aabbs.size()
	world.push_aabb(x_min, x_max, y_min, y_max, z_min, z_max)
	world.push_object(kind, object_index, 1, children_size, -1)


func set_box_data(world: WorldData, instance: MeshInstance3D, data: BoxMesh) -> void:
	set_bounding_box_data(world, instance, 6)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Plane
	#var object_index: int = world.planes.size()
	var half_size: Vector3 = data.size / 2.0
	var mat := get_material(instance.material_override, data.surface_get_material(0))
	# Front facing plane 
	#  v ---
	#   |   |
	#  q --- u
	
	var bbl := instance.to_global(Vector3(-half_size.x, -half_size.y, -half_size.z))
	var bbr := instance.to_global(Vector3(half_size.x, -half_size.y, -half_size.z))
	var bfr := instance.to_global(Vector3(half_size.x, -half_size.y, half_size.z))
	var bfl := instance.to_global(Vector3(-half_size.x, -half_size.y, half_size.z))
	
	var tbl := instance.to_global(Vector3(-half_size.x, half_size.y, -half_size.z))
	var tbr := instance.to_global(Vector3(half_size.x, half_size.y, -half_size.z))
	var tfr := instance.to_global(Vector3(half_size.x, half_size.y, half_size.z))
	var tfl := instance.to_global(Vector3(-half_size.x, half_size.y, half_size.z))
	
	# Bottom
	#var bottom_q: Vector3 = bbl
	var bottom_u: Vector3 = bbr - bbl
	var bottom_v: Vector3 = bfl - bbl
	var object_index: int = world.data_size
	world.pack_vec3(bbl)
	world.pack_vec3(bottom_u)
	world.pack_vec3(bottom_v)
	set_object_data(world, kind, object_index, 1, mat)
	
	# Back
	#var back_q: Vector3 = bbr
	var back_u: Vector3 = bbl - bbr
	var back_v: Vector3 = tbr - bbr
	object_index = world.data_size
	world.pack_vec3(bbr)
	world.pack_vec3(back_u)
	world.pack_vec3(back_v)
	set_object_data(world, kind, object_index, 1, mat)
	
	# Right
	#var right_q: Vector3 = bfr
	var right_u: Vector3 = bbr - bfr
	var right_v: Vector3 = tfr - bfr
	object_index = world.data_size
	world.pack_vec3(bfr)
	world.pack_vec3(right_u)
	world.pack_vec3(right_v)
	set_object_data(world, kind, object_index, 1, mat)
	
	# Front
	#var front_q: Vector3 = bfl
	var front_u: Vector3 = bfr - bfl
	var front_v: Vector3 = tfl - bfl
	object_index = world.data_size
	world.pack_vec3(bfl)
	world.pack_vec3(front_u)
	world.pack_vec3(front_v)
	set_object_data(world, kind, object_index, 1, mat)
	
	# Left
	#var left_q: Vector3 = bbl
	var left_u: Vector3 = bfl - bbl
	var left_v: Vector3 = tbl - bbl
	object_index = world.data_size
	world.pack_vec3(bbl)
	world.pack_vec3(left_u)
	world.pack_vec3(left_v)
	set_object_data(world, kind, object_index, 1, mat)
	
	# Top
	#var top_q: Vector3 = tfl
	var top_u: Vector3 = tfr - tfl
	var top_v: Vector3 = tbl - tfl
	object_index = world.data_size
	world.pack_vec3(tfl)
	world.pack_vec3(top_u)
	world.pack_vec3(top_v)
	set_object_data(world, kind, object_index, 1, mat)


func set_plane_data(world_data: WorldData, instance: MeshInstance3D, data: PlaneMesh) -> void:
	set_bounding_box_data(world_data, instance, 1)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Plane
	var object_index: int = world_data.data_size
	var size: Vector2 = data.size
	var half_size: Vector2 = size / 2.0
	var mat := get_material(instance.material_override, data.surface_get_material(0))
	
	# WARNING: Currently only 'Face Z' orientation works.
	# TODO: Support different orientation options.
	
	# Global position of bottom left
	var q: Vector3 = instance.to_global(Vector3(-half_size.x, -half_size.y, 0.0))
	
	# TODO: Look into smarter ways for these next 2 directions
	# This works but idk if its ideal
	
	# Direction to bottom right
	var u: Vector3 = instance.to_global(Vector3(+half_size.x, -half_size.y, 0.0)) - q
	
	# Direction to top left
	var v: Vector3 = instance.to_global(Vector3(-half_size.x, +half_size.y, 0.0)) - q
	
	world_data.pack_vec3(q)
	world_data.pack_vec3(u)
	world_data.pack_vec3(v)
	set_object_data(world_data, kind, object_index, 1, mat)


func set_sphere_data(world_data: WorldData, instance: MeshInstance3D, data: SphereMesh) -> void:
	set_bounding_box_data(world_data, instance, 1)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Sphere
	var object_index: int = world_data.data_size
	var mat := get_material(instance.material_override, data.surface_get_material(0))
	set_object_data(world_data, kind, object_index, 1, mat)
	world_data.pack_vec3(instance.global_position)
	world_data.pack_float(data.radius)


func set_object_data(world_data: WorldData, kind: WorldData.ObjectKind, object_index: int, data_count: int, material: StandardMaterial3D) -> void:
	if material == null:
		material = StandardMaterial3D.new()
	
	var material_index
	var albedo_texture := -1
	
	if world_data.visited_materials.has(material):
		material_index = world_data.visited_materials.get(material)
		albedo_texture = world_data.visited_textures.get(material.albedo_texture, -1)
	else:
		material_index = world_data.colours.size()
		world_data.colours.push_back(material.albedo_color)
		world_data.emission_colours.push_back(material.emission)
		world_data.percent_specular.push_back(material.metallic)
		world_data.roughness.push_back(material.roughness)
		
		if material.emission_enabled:
			world_data.emission_strengths.push_back(material.emission_energy_multiplier)
		else:
			world_data.emission_strengths.push_back(0.0)
		
		if material.albedo_texture != null:
			albedo_texture = world_data.textures.size()
			world_data.textures.push_back(material.albedo_texture)
			world_data.visited_textures.set(material.albedo_texture, albedo_texture)
		
		world_data.visited_materials.set(material, material_index)
	
	world_data.push_object(kind, object_index, data_count, material_index, albedo_texture)




func get_material(override, mesh_material) -> Material:
	if override:
		return override
	if mesh_material:
		return mesh_material
	return StandardMaterial3D.new()
