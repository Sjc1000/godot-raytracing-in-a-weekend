extends TextureRect

@onready var sub_viewport: SubViewport = %SubViewport
@onready var first_pass: MeshInstance3D = %FirstPass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if first_pass.visible:
		var text: Image = sub_viewport.get_texture().get_image()
		text.convert(Image.FORMAT_RGB8)
		var img: ImageTexture = ImageTexture.create_from_image(text)
		texture = img
