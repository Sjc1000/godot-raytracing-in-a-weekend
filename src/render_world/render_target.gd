extends ColorRect
class_name RenderTarget



@export var counts: WorldStatusCountsResource

@onready var shader: ShaderMaterial = material


#var rendered_frames := 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	counts.rendered_frames += 1
	
	if (counts.rendered_frames % 10) == 0:
		var fps = Engine.get_frames_per_second()
		counts.avg_fps = (counts.avg_fps * (counts.rendered_frames - 1.0) + fps) / counts.rendered_frames;
		counts.emit_changed()
	
	shader.set_shader_parameter("frame", counts.rendered_frames)
