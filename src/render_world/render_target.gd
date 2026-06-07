extends ColorRect
class_name RenderTarget

@onready var shader: ShaderMaterial = material


var rendered_frames := 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	rendered_frames += 1
	#print(rendered_frames)
	shader.set_shader_parameter("frame", rendered_frames)
