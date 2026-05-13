extends Node3D
class_name RenderWorld


@onready var shader: ShaderMaterial = %RenderTarget.mesh.material
@onready var object_anchor: Node3D = %ObjectAnchor
@onready var render_target: MeshInstance3D = %RenderTarget


func _ready() -> void:
	render_target.visible = true
	
	var data := WorldData.new()
	
	for object: RTMeshInstance3D in object_anchor.get_children():
		object.set_data(data)

	shader.set_shader_parameter("object_count", data.object_count)
	shader.set_shader_parameter("spheres", data.spheres)
