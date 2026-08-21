extends Node
class_name RenderSettingsUniforms


@onready var color_rect: ColorRect = %RenderTarget
@onready var shader: ShaderMaterial = %RenderTarget.material


func update_settings(settings: RenderSettings) -> void:
	shader.set_shader_parameter("max_bounces", settings.max_bounces)
	shader.set_shader_parameter("num_rays_per_pixel", settings.num_rays_per_pixel)
	shader.set_shader_parameter("filter", settings.filter)
