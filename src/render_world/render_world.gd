extends SubViewportContainer
class_name RenderWorld


#@onready var shader: ShaderMaterial = %FirstPass.mesh.material
#
#@onready var object_anchor: Node3D = %ObjectAnchor
#@onready var render_target: MeshInstance3D = %FirstPass
#@onready var sub_viewport: SubViewport = %SubViewport
#@onready var scene_anchor: Node3D = %SceneAnchor
#
#var rendered_frames := 0
#var clear_next := false
#
#
#
#func _ready() -> void:
	#render_target.visible = true
	#
	#var data := WorldData.new()
	#
	#for object: RTMeshInstance3D in object_anchor.get_children():
		#object.set_data(data)
#
	##print(data)
	#shader.set_shader_parameter("object_count", data.objects.size())
	#shader.set_shader_parameter("objects", data.objects)
	#shader.set_shader_parameter("spheres", data.spheres)
	#shader.set_shader_parameter("planes", data.planes)
	#
	#shader.set_shader_parameter("colours", data.colours)
	#shader.set_shader_parameter("emission_colours", data.emission_colours)
	#shader.set_shader_parameter("emission_strengths", data.emission_strengths)
	#shader.set_shader_parameter("rendered_frames", rendered_frames)
#
#func _unhandled_input(event: InputEvent) -> void:
	#if Input.is_action_just_pressed("toggle_render_world"):
		#render_target.visible = not render_target.visible
		##scene_anchor.visible = render_target.visible == false
