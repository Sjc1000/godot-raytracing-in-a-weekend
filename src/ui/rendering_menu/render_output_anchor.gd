extends Control
class_name RenderOutputAnchor


@export var view_compare: ViewCompare
@export var render_output: TextureRect


@onready var initial_size := size
@onready var initial_pos := position


func set_fallback_texture(texture: Texture2D) -> void:
	render_output.texture = texture
	set_game_texture(texture)
	set_raytrace_texture(texture)


func set_output_texture(texture: Texture2D) -> void:
	render_output.texture = texture


func set_game_texture(texture: Texture2D) -> void:
	view_compare.set_left_texture(texture)


func set_raytrace_texture(texture: Texture2D) -> void:
	view_compare.set_right_texture(texture)


func toggle_view_compare(toggled_on: bool) -> void:
	if toggled_on:
		view_compare.show()
	else:
		view_compare.hide()


func toggle_fullscreen() -> void:
	top_level = not top_level
	
	if top_level:
		size = get_viewport_rect().size
		position = Vector2.ZERO
	else:
		size = get_parent_area_size()
	
	await get_tree().process_frame
	view_compare.update_separator_position()


func is_fullscreen() -> bool:
	return top_level
