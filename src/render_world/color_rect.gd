extends ColorRect

@onready var sub_viewport: SubViewport = %SubViewport
@onready var texture_rect: TextureRect = %TextureRect


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var texture: ViewportTexture = sub_viewport.get_texture()
	texture_rect.texture = texture
