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

	shader.set_shader_parameter("object_count", data.objects.size())
	shader.set_shader_parameter("objects", data.objects)
	shader.set_shader_parameter("colours", data.colours)
	shader.set_shader_parameter("spheres", data.spheres)


func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("toggle_render_world"):
		render_target.visible = not render_target.visible
