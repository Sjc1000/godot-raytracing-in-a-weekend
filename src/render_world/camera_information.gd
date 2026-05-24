extends Node


@onready var color_rect: ColorRect = %RenderTarget
@onready var shader: ShaderMaterial = %RenderTarget.material

@export var camera: Camera3D



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var camera_position := camera.global_transform.origin
	var camera_rotation := camera.global_transform.basis
	var aspect := color_rect.size.x / color_rect.size.y
	
	shader.set_shader_parameter("camera_position", camera_position)
	shader.set_shader_parameter("camera_rotation", camera_rotation)
	shader.set_shader_parameter("camera_vfov", camera.fov)
	shader.set_shader_parameter("camera_aspect", aspect)
