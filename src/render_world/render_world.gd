extends SubViewportContainer
class_name RenderWorld


@export var sub_viewport: SubViewport
@export var render_target: RenderTarget
@onready var camera_information: Node = %camera_information


func _on_visibility_changed() -> void:
	if visible:
		var camera := get_viewport().get_camera_3d()
		camera_information.camera = camera
		render_target.show()
	else:
		render_target.hide()
