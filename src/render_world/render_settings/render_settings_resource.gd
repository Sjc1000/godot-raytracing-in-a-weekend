extends Resource
class_name RenderSettings


@export var max_bounces: int = 2:
	set(value):
		var has_changed := value != max_bounces
		max_bounces = value
		if has_changed:
			emit_changed()


@export var num_rays_per_pixel: int = 1:
	set(value):
		var has_changed := value != num_rays_per_pixel
		num_rays_per_pixel = value
		if has_changed:
			emit_changed()
