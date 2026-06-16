extends State

@export var world_manager: WorldManager
@export var ui: Ui

@onready var rendering_menu: State = %RenderingMenu

var restart_on_exit := false


func enter() -> void:
	restart_on_exit = not world_manager.render_world.status.paused and not world_manager.render_world.status.stopped
	world_manager.world_enabled = true
	world_manager.render_world.stop()
	if not restart_on_exit:
		ui.rendering_menu.render_output.set_fallback_texture(world_manager.game_viewport.get_texture())
		ui.rendering_menu.toggle_compare(false)
		ui.rendering_menu.reset_compare_button()


func exit() -> void:
	world_manager.world_enabled = false
	if restart_on_exit:
		world_manager.render_world.start()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("toggle_render_world"):
			state_change_request.emit(rendering_menu)
			get_viewport().set_input_as_handled()
		
		elif event.is_action_pressed("toggle_fullscreen"):
			ui.toggle_render_fullscreen()
			get_viewport().set_input_as_handled()
		
		elif event.is_action_pressed("ui_cancel"):
			state_change_request.emit(rendering_menu)
			get_viewport().set_input_as_handled()
		
		#elif event.is_action_pressed("toggle_render_paused"):
			#if not ui.fullscreen_output_anchor.visible:
				#ui.toggle_render_fullscreen()
			#var tex := world_manager.render_world.render_viewport.get_texture()
			#ui.rendering_menu.render_output.texture = tex
			#restart_on_exit = true
			#state_change_request.emit(rendering_menu)
