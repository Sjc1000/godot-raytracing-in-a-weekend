extends Control
class_name Ui

signal selected_scene(selection: SceneSelection)
signal load_selected()
signal toggle_rendering(rendering: bool)
signal reset_render()
signal control_world()


@export var world_manager: WorldManager
@export var render_world: RenderWorld
@export var game_viewport: Viewport


@onready var main_menu: MainMenu = %MainMenu
@onready var rendering_menu: HBoxContainer = %RenderingMenu
@onready var render_output: TextureRect = %RenderOutput
@onready var rendering_container: MarginContainer = %RenderingContainer

@onready var enabled: CheckButton = %Enabled
@onready var sidebar: PanelContainer = %Sidebar
@onready var fullscreen_output: TextureRect = %FullscreenOutput


func _ready() -> void:
	main_menu.game_viewport = game_viewport
	
	render_output.texture = game_viewport.get_texture()
	fullscreen_output.texture = render_world.render_viewport.get_texture()
	
	main_menu.show()
	rendering_container.hide()
	fullscreen_output.hide()


func _unhandled_input(_event: InputEvent) -> void:
	if main_menu.visible:
		return
	
	if Input.is_action_just_pressed("toggle_fullscreen"):
		toggle_fullscreen()
		get_viewport().set_input_as_handled()
	
	elif Input.is_action_just_pressed("toggle_render_paused"):
		var pause := not render_world.paused
		enabled.button_pressed = not pause
		get_viewport().set_input_as_handled()
	
	elif Input.is_action_just_pressed("render_reset"):
		reset_render.emit()
		get_viewport().set_input_as_handled()
	
	elif Input.is_action_just_pressed("render_take_screenshot"):
		screenshot()
		get_viewport().set_input_as_handled()



func reset_enabled() -> void:
	enabled.button_pressed = false


func toggle_fullscreen() -> void:
	var fullscreen := not fullscreen_output.visible
	fullscreen_output.visible = fullscreen
	rendering_container.visible = not fullscreen


func screenshot() -> void:
	var scene := world_manager.loaded_scene
	var img := render_world.render_viewport.get_texture().get_image()
	var path := "screenshots/%s" % [scene.name]
	
	var user_data := DirAccess.open("user://")
	if not user_data.dir_exists(path):
		user_data.make_dir_recursive(path)
	
	var time := int(Time.get_unix_time_from_system())
	img.save_png("user://%s/%d.png" % [path, time])


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if render_world.paused:
			render_output.texture = game_viewport.get_texture()


func _on_main_menu_selected_scene(selection: SceneSelection) -> void:
	selected_scene.emit(selection)


func _on_main_menu_load_selected() -> void:
	load_selected.emit()
	main_menu.hide()
	rendering_container.show()


func _on_render_toggled(toggled_on: bool) -> void:
	if toggled_on:
		render_output.texture = render_world.render_viewport.get_texture()
	toggle_rendering.emit(toggled_on)


func _on_back_pressed() -> void:
	render_output.texture = game_viewport.get_texture()
	toggle_rendering.emit(false)
	reset_render.emit()
	reset_enabled()
	
	rendering_container.hide()
	main_menu.show()


func _on_fullscreen_pressed() -> void:
	toggle_fullscreen()


func _on_reset_pressed() -> void:
	reset_render.emit()


func _on_screenshot_pressed() -> void:
	screenshot()


func _on_control_world_pressed() -> void:
	control_world.emit()
