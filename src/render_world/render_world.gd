extends Node3D
class_name RenderWorld


@onready var shader: ShaderMaterial = %RenderTarget.mesh.material


func _ready() -> void:
	shader.set_shader_parameter("object_count", 2)
	shader.set_shader_parameter("spheres", [
		Vector4(0.0, 0.0, -1.0, 0.5),
		Vector4(0.0, -100.5, -1.0, 100.0),
	])
