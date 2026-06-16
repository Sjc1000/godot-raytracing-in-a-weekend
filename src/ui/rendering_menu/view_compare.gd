extends Control
class_name ViewCompare

@export var v_separator: VSeparator
@onready var shader: ShaderMaterial = %ColorRect.material

var dragging := false
var mouse_offset_x := 0.0
var position_ratio := 0.5

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if dragging:
		v_separator.position.x = clampf(get_local_mouse_position().x - mouse_offset_x, 0.0, size.x)
		position_ratio = ((v_separator.position.x + (v_separator.size.x / 2.0)) / size.x) 
		shader.set_shader_parameter("position", position_ratio)


func update_separator_position() -> void:
	v_separator.position.x = (size.x * position_ratio) - (v_separator.size.x / 2.0)


func set_left_texture(texture: Texture2D) -> void:
	shader.set_shader_parameter("left", texture)


func set_right_texture(texture: Texture2D) -> void:
	shader.set_shader_parameter("right", texture)


func _on_v_separator_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		dragging = event.pressed
		mouse_offset_x = get_local_mouse_position().x - v_separator.position.x


func _on_color_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		dragging = event.pressed
