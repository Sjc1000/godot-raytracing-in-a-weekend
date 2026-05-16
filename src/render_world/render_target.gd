extends MeshInstance3D




@onready var shader: ShaderMaterial = mesh.material
@onready var sub_viewport: SubViewport = %SubViewport

var clear_next := false
var rendered_frames := 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle_render_world"):
		visible = not visible
	
	if visible:
		if clear_next:
			var size := sub_viewport.get_texture().get_size()
			var empty_image := Image.create_empty(size.x, size.y, false, Image.Format.FORMAT_RGB16)
			var empty_texture := ImageTexture.create_from_image(empty_image)
			shader.set_shader_parameter("previous", empty_texture)
			clear_next = false
		else:
			var texture: ViewportTexture = sub_viewport.get_texture()
			shader.set_shader_parameter("previous", texture)
		
		rendered_frames += 1
		shader.set_shader_parameter("rendered_frames", rendered_frames)
	else:
		rendered_frames = 0
		clear_next = true
