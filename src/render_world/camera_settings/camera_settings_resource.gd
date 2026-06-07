extends Resource
class_name CameraSettings


@export var focus: float = 2.0:
	set(value):
		var has_changed := value != focus
		focus = value
		if has_changed:
			emit_changed()


@export var exposure: float = 1.0:
	set(value):
		var has_changed := value != exposure
		exposure = value
		if has_changed:
			emit_changed()

@export var gamma: float = 1.0:
	set(value):
		var has_changed := value != gamma
		gamma = value
		if has_changed:
			emit_changed()
