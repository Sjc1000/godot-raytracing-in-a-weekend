extends ColorRect
class_name RenderTarget

@onready var shader: ShaderMaterial = material


var rendered_frames := 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if not visible: return
	
	rendered_frames += 1
	shader.set_shader_parameter("frame", rendered_frames)


func _on_visibility_changed() -> void:
	if visible:
		rendered_frames = 0
