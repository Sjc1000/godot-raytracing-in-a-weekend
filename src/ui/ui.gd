extends Control
class_name Ui

signal selected_scene(selection: SceneSelection)
signal load_selected()


@export var world_manager: WorldManager

@export var main_menu: MainMenu
@export var rendering_menu: RenderingMenu
@export var fullscreen_output: TextureRect


func _ready() -> void:
	var settings := world_manager.render_world.render_settings
	rendering_menu.render_settings_ui.settings = settings
	rendering_menu.render_settings_ui.populate()
	
	var camera_settings := world_manager.render_world.camera_settings
	rendering_menu.camera_settings_ui.settings = camera_settings
	rendering_menu.camera_settings_ui.populate()
	
	var status := world_manager.render_world.status
	rendering_menu.world_status = status
	
	main_menu.show()
	rendering_menu.hide()


func show_rendering_menu() -> void:
	rendering_menu.show()
	main_menu.hide()


func toggle_render_fullscreen() -> void:
	fullscreen_output.visible = not fullscreen_output.visible
	rendering_menu.visible = not fullscreen_output.visible


func _on_main_menu_selected_scene(selection: SceneSelection) -> void:
	selected_scene.emit(selection)


func _on_main_menu_load_selected() -> void:
	load_selected.emit()
