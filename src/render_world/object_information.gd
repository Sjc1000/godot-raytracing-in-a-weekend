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
	

func set_plane_data(world_data: WorldData, instance: MeshInstance3D, data: PlaneMesh) -> void:
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Plane
	var object_index: int = world_data.planes.size()
	var material_index: int = set_material_data(world_data, data.material)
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
	world_data.objects.push_back(Vector3i(kind, object_index, material_index))


func set_sphere_data(world_data: WorldData, instance: MeshInstance3D, data: SphereMesh) -> void:
	var kind: WorldData.ObjectKind = WorldData.ObjectKind.Sphere
	var object_index: int = world_data.spheres.size()
	var material_index: int = set_material_data(world_data, data.material)
	
	world_data.spheres.push_back(Vector4(instance.global_position.x, instance.global_position.y, instance.global_position.z, data.radius))
	world_data.objects.push_back(Vector3i(kind, object_index, material_index))


func set_material_data(world_data: WorldData, material: StandardMaterial3D) -> int:
	if material == null:
		material = StandardMaterial3D.new()
	
	var material_index
	if world_data.visited_materials.has(material):
		material_index = world_data.visited_materials.get(material)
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
		
		world_data.visited_materials.set(material, material_index)
	return material_index
