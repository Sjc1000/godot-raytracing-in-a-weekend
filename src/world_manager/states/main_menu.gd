extends State


@export var world_manager: WorldManager
@export var ui: Ui

@onready var rendering_menu: State = %RenderingMenu


func enter() -> void:
	if not world_manager.render_world.is_stopped():
		world_manager.render_world.stop()
	
	ui.rendering_menu.toggle_compare(false)
	ui.rendering_menu.reset_compare_button()
	ui.main_menu.show()
	ui.main_menu.game_scene_texture.texture = world_manager.game_viewport.get_texture()
	
	ui.main_menu.selected_scene.connect(_on_main_menu_select_scene)
	ui.main_menu.load_selected.connect(_on_main_menu_load_scene)


func exit() -> void:
	var tex: ViewportTexture = world_manager.game_viewport.get_texture()
	ui.rendering_menu.render_output.set_fallback_texture(tex)
	
	ui.main_menu.hide()
	ui.main_menu.selected_scene.disconnect(_on_main_menu_select_scene)
	ui.main_menu.load_selected.disconnect(_on_main_menu_load_scene)


func _on_main_menu_select_scene(scene: SceneSelection) -> void:
	world_manager.select_scene(scene.scene)


func _on_main_menu_load_scene() -> void:
	world_manager.load_scene()
	state_change_request.emit(rendering_menu)
