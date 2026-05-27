extends Resource
class_name WorldData

enum ObjectKind {
	Sphere = 0,
	Plane = 1,
	BoundingBox = 2,
}


# (object_kind, object_index, [material_index | children_count])
@export var objects: Array[Vector3i]

# Object Data
@export var spheres: Array[Vector4]

@export var planes: Array[Vector3]

# [x_min, x_max, y_min, y_max, z_min, z_max, ...]
@export var aabbs: Array[float]


# Material Data
@export var colours: Array[Color]

@export var emission_colours: Array[Color]
@export var emission_strengths: Array[float]

@export var percent_specular: Array[float]
@export var roughness: Array[float]

var visited_materials: Dictionary[StandardMaterial3D, int]


func push_aabb(x_min: float, x_max: float, y_min: float, y_max: float, z_min: float, z_max: float) -> void:
	aabbs.push_back(x_min)
	aabbs.push_back(x_max)
	aabbs.push_back(y_min)
	aabbs.push_back(y_max)
	aabbs.push_back(z_min)
	aabbs.push_back(z_max)
