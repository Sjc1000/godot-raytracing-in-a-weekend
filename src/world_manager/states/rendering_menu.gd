extends State

@export var ui: Ui
@export var world_manager: WorldManager

@onready var main_menu: State = %MainMenu
@onready var controlling_world: State = %ControllingWorld


var autostart_next_toggle := false


func enter() -> void:
	ui.rendering_menu.show()
	ui.rendering_menu.exit.connect(_on_rendering_menu_exit)
	ui.rendering_menu.start_tracing.connect(start_tracing)
	ui.rendering_menu.stop_tracing.connect(stop_tracing)
	ui.rendering_menu.pause_tracing.connect(pause_tracing)
	ui.rendering_menu.unpause_tracing.connect(unpause_tracing)
	ui.rendering_menu.toggle_fullscreen.connect(toggle_fullscreen)
	ui.rendering_menu.control_world.connect(control_world)
	ui.rendering_menu.screenshot.connect(world_manager.screenshot)


func exit() -> void:
	ui.rendering_menu.hide()
	ui.rendering_menu.exit.disconnect(_on_rendering_menu_exit)
	ui.rendering_menu.start_tracing.disconnect(start_tracing)
	ui.rendering_menu.stop_tracing.disconnect(stop_tracing)
	ui.rendering_menu.pause_tracing.disconnect(pause_tracing)
	ui.rendering_menu.unpause_tracing.disconnect(unpause_tracing)
	ui.rendering_menu.toggle_fullscreen.disconnect(toggle_fullscreen)
	ui.rendering_menu.control_world.disconnect(control_world)
	ui.rendering_menu.screenshot.disconnect(world_manager.screenshot)


func unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("toggle_render_world"):
			control_world()
			get_viewport().set_input_as_handled()
		
		elif event.is_action_pressed("toggle_fullscreen"):
			toggle_fullscreen()
			get_viewport().set_input_as_handled()
		
		elif event.is_action_pressed("ui_cancel"):
			if ui.fullscreen_output.visible:
				toggle_fullscreen()
				get_viewport().set_input_as_handled()
		
		elif event.is_action_pressed("render_take_screenshot"):
			world_manager.screenshot()
			get_viewport().set_input_as_handled()


func control_world() -> void:
	state_change_request.emit(controlling_world)


func start_tracing() -> void:
	world_manager.render_world.start()
	var tex := world_manager.render_world.render_viewport.get_texture()
	ui.rendering_menu.render_output.texture = tex
	ui.fullscreen_output.texture = tex


func stop_tracing() -> void:
	world_manager.render_world.stop()


func pause_tracing() -> void:
	world_manager.render_world.pause()


func unpause_tracing() -> void:
	world_manager.render_world.unpause()


func toggle_fullscreen() -> void:
	if not ui.fullscreen_output.visible:
		ui.rendering_menu.hide()
		ui.fullscreen_output.show()
	else:
		ui.rendering_menu.show()
		ui.fullscreen_output.hide()


func _on_rendering_menu_exit() -> void:
	state_change_request.emit(main_menu)
