extends Resource
class_name WorldData

enum ObjectKind {
	Sphere = 0,
	Plane = 1,
}

#enum MaterialKind {
	#Lambertian = 0,
	#Metal = 1,
	#Emissive = 2,
#}



# (object_kind, object_index, material_index)
@export var objects: Array[Vector3i]

# Object Data
@export var spheres: Array[Vector4]

@export var planes: Array[Vector3]




# Material Data
@export var colours: Array[Color]

@export var emission_colours: Array[Color]
@export var emission_strengths: Array[float]

@export var percent_specular: Array[float]
@export var roughness: Array[float]

var visited_materials: Dictionary[StandardMaterial3D, int]
