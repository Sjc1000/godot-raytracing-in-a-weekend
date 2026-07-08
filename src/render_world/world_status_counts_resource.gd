extends Resource
class_name WorldStatusCountsResource


@export var rendered_frames: int = 0:
	set(value):
		if value != rendered_frames:
			rendered_frames = value
			emit_changed()


@export var avg_fps: float = 0.0:
	set(value):
		if value != avg_fps:
			avg_fps = value
			emit_changed()
