@tool
extends Node


@onready var color_rect: ColorRect = %RenderTarget
@onready var shader: ShaderMaterial = %RenderTarget.material

@export var scene_anchor: Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_object_uniforms()


func set_object_uniforms():
	var world := get_world_data()
	print(world)
	shader.set_shader_parameter("object_count", world.objects.size())
	shader.set_shader_parameter("objects", world.objects)
	shader.set_shader_parameter("spheres", world.spheres)
	shader.set_shader_parameter("planes", world.planes)
	shader.set_shader_parameter("aabbs", world.aabbs)
	shader.set_shader_parameter("textures", world.textures)
	#shader.set_shader_parameter("boxes", world.boxes)
	
	shader.set_shader_parameter("colours", world.colours)
	shader.set_shader_parameter("emission_colours", world.emission_colours)
	shader.set_shader_parameter("emission_strengths", world.emission_strengths)
	shader.set_shader_parameter("percent_specular", world.percent_specular)
	shader.set_shader_parameter("roughness", world.roughness)


func get_world_data() -> WorldData:
	var world := WorldData.new()
	walk_world_recursive(world, scene_anchor)
	return world

func walk_world_recursive(world: WorldData, node: Node3D) -> void:
	for obj in node.get_children():
		if obj is MeshInstance3D:
			set_object_uniform(world, obj)
		
		if obj is Node3D:
			walk_world_recursive(world, obj)


func set_object_uniform(world: WorldData, instance: MeshInstance3D):
	#print(mesh)
	var mesh := instance.mesh
	if mesh is SphereMesh:
		set_sphere_data(world, instance, mesh)
	elif mesh is PlaneMesh:
		set_plane_data(world, instance, mesh)
	elif mesh is BoxMesh:
		set_box_data(world, instance, mesh)
	else:
		push_warning("Unsupported mesh type: ", mesh)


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
	world.push_object(kind, object_index, children_size, -1)


func set_box_data(world: WorldData, instance: MeshInstance3D, data: BoxMesh) -> void:
	set_bounding_box_data(world, instance, 6)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Plane
	#var object_index: int = world.planes.size()
	var half_size: Vector3 = data.size / 2.0
	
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
	var object_index: int = world.planes.size()
	world.planes.push_back(bbl)
	world.planes.push_back(bottom_u)
	world.planes.push_back(bottom_v)
	set_object_data(world, kind, object_index, data.material)
	
	# Back
	#var back_q: Vector3 = bbr
	var back_u: Vector3 = bbl - bbr
	var back_v: Vector3 = tbr - bbr
	object_index += 3
	world.planes.push_back(bbr)
	world.planes.push_back(back_u)
	world.planes.push_back(back_v)
	set_object_data(world, kind, object_index, data.material)
	
	# Right
	#var right_q: Vector3 = bfr
	var right_u: Vector3 = bbr - bfr
	var right_v: Vector3 = tfr - bfr
	object_index += 3
	world.planes.push_back(bfr)
	world.planes.push_back(right_u)
	world.planes.push_back(right_v)
	set_object_data(world, kind, object_index, data.material)
	
	# Front
	#var front_q: Vector3 = bfl
	var front_u: Vector3 = bfr - bfl
	var front_v: Vector3 = tfl - bfl
	object_index += 3
	world.planes.push_back(bfl)
	world.planes.push_back(front_u)
	world.planes.push_back(front_v)
	set_object_data(world, kind, object_index, data.material)
	
	# Left
	#var left_q: Vector3 = bbl
	var left_u: Vector3 = bfl - bbl
	var left_v: Vector3 = tbl - bbl
	object_index += 3
	world.planes.push_back(bbl)
	world.planes.push_back(left_u)
	world.planes.push_back(left_v)
	set_object_data(world, kind, object_index, data.material)
	
	# Top
	#var top_q: Vector3 = tfl
	var top_u: Vector3 = tfr - tfl
	var top_v: Vector3 = tbl - tfl
	object_index += 3
	world.planes.push_back(tfl)
	world.planes.push_back(top_u)
	world.planes.push_back(top_v)
	set_object_data(world, kind, object_index, data.material)


func set_plane_data(world_data: WorldData, instance: MeshInstance3D, data: PlaneMesh) -> void:
	set_bounding_box_data(world_data, instance, 1)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Plane
	var object_index: int = world_data.planes.size()
	#var material_index: int = set_material_data(world_data, data.material)
	var size: Vector2 = data.size
	var half_size: Vector2 = size / 2.0
	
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
	
	world_data.planes.push_back(q)
	world_data.planes.push_back(u)
	world_data.planes.push_back(v)
	set_object_data(world_data, kind, object_index, data.material)


func set_sphere_data(world_data: WorldData, instance: MeshInstance3D, data: SphereMesh) -> void:
	set_bounding_box_data(world_data, instance, 1)
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Sphere
	var object_index: int = world_data.spheres.size()
	set_object_data(world_data, kind, object_index, data.material)
	world_data.spheres.push_back(Vector4(instance.global_position.x, instance.global_position.y, instance.global_position.z, data.radius))


func set_object_data(world_data: WorldData, kind: WorldData.ObjectKind, object_index: int, material: StandardMaterial3D) -> void:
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
	
	world_data.push_object(kind, object_index, material_index, albedo_texture)
