extends Node
class_name CameraUniforms

@export var camera_settings: CameraSettings

@onready var color_rect: ColorRect = %RenderTarget
@onready var shader: ShaderMaterial = %RenderTarget.material


var camera: Camera3D

func load_world(anchor: Node3D) -> void:
	camera = anchor.get_viewport().get_camera_3d()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if camera == null: return
	var camera_position := camera.global_transform.origin
	var camera_rotation := camera.global_transform.basis
	var aspect := color_rect.size.x / color_rect.size.y
	
	shader.set_shader_parameter("camera_position", camera_position)
	shader.set_shader_parameter("camera_rotation", camera_rotation)
	shader.set_shader_parameter("camera_vfov", camera.fov)
	shader.set_shader_parameter("camera_aspect", aspect)
	
	shader.set_shader_parameter("camera_focus", camera_settings.focus)
	shader.set_shader_parameter("camera_exposure", camera_settings.exposure)
	shader.set_shader_parameter("camera_gamma", camera_settings.gamma)
