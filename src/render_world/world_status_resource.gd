extends Resource
class_name WorldStatusResource


@export var counts: WorldStatusCountsResource

@export var stopped := true:
	set(value):
		var has_changed = value != stopped
		if has_changed:
			stopped = value
			emit_changed()

@export var paused := true:
	set(value):
		var has_changed = value != paused
		if has_changed:
			paused = value
			emit_changed()
