extends Resource
class_name WorldData

enum ObjectKind {
	Sphere = 0,
	Plane = 1,
	BoundingBox = 2,
	TriangleList = 3,
	Ring = 4,
}


# (object_kind, object_index, [material_index | children_count], albedo_texture)
@export var objects: Array[int]

# Object Data
@export var data: PackedFloat64Array


# [x_min, x_max, y_min, y_max, z_min, z_max, ...]
@export var aabbs: Array[float]


# Material Data
@export var colours: Array[Color]

@export var emission_colours: Array[Color]
@export var emission_strengths: Array[float]

@export var percent_specular: Array[float]
@export var roughness: Array[float]

@export var textures: Array[Texture2D]

@export var sky_energy: float = 1.0
@export var sky_top_colour: Color
@export var sky_bottom_colour: Color

var visited_materials: Dictionary[StandardMaterial3D, int]
var visited_textures: Dictionary[Texture2D, int]

var data_size: int = 0


func pack_vec3(v: Vector3) -> void:
	data.push_back(v.x)
	data.push_back(v.y)
	data.push_back(v.z)
	data_size += 3


func pack_float(v: float) -> void:
	data.push_back(v)
	data_size += 1


func push_object(kind: ObjectKind, index: int, data_count: int, material_index: int, albedo_texture_index: int):
	objects.push_back(kind)
	objects.push_back(index)
	objects.push_back(data_count)
	objects.push_back(material_index)
	objects.push_back(albedo_texture_index)


func push_aabb(x_min: float, x_max: float, y_min: float, y_max: float, z_min: float, z_max: float) -> void:
	aabbs.push_back(x_min)
	aabbs.push_back(x_max)
	aabbs.push_back(y_min)
	aabbs.push_back(y_max)
	aabbs.push_back(z_min)
	aabbs.push_back(z_max)
