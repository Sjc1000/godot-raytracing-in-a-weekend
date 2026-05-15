extends Resource
class_name WorldData

enum ObjectKind {
	Sphere = 0,
}


@export var object_count: int
@export var objects: Array[Vector3i]

# Object Data
@export var spheres: Array[Vector4]

# Material Data
@export var colours: Array[Color]


var visited_materials: Dictionary[StandardMaterial3D, int]
