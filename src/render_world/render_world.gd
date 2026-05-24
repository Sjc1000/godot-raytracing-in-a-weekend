extends SubViewportContainer
class_name RenderWorld


@export var sub_viewport: SubViewport
@export var render_target: RenderTarget


func _on_visibility_changed() -> void:
	if visible:
		render_target.show()
	else:
		render_target.hide()
