extends Node3D
class_name WorldManager

@export var game_viewport: Viewport
@export var render_world: RenderWorld
@export var ui: Ui


var world_enabled := false:
	set(new):
		world_enabled = new
		update_world()


var loaded_scene: Node3D
var rendering: bool = false


func _ready() -> void:
	loaded_scene = game_viewport.get_child(0)


func _process(delta: float) -> void:
	#if get_viewport().is_input_handled(): return
	if Input.is_action_just_pressed("toggle_render_world"):
		world_enabled = not world_enabled


func select_scene(scene: PackedScene) -> void:
	if loaded_scene:
		loaded_scene.queue_free()
	
	var instance: Node3D = scene.instantiate()
	game_viewport.add_child(instance)
	loaded_scene = instance



func update_world() -> void:
	if world_enabled:
		render_world.stop()
		ui.hide()
		game_viewport.process_mode = Node.PROCESS_MODE_INHERIT
		ui.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		if rendering:
			render_world.unpause()
		
		ui.show()
		game_viewport.process_mode = Node.PROCESS_MODE_DISABLED
		ui.process_mode = Node.PROCESS_MODE_INHERIT


func _on_ui_control_world() -> void:
	world_enabled = not world_enabled


func _on_ui_selected_scene(selection: SceneSelection) -> void:
	select_scene(selection.scene)


func _on_ui_toggle_rendering(is_rendering: bool) -> void:
	rendering = is_rendering
	if rendering:
		render_world.unpause()
	else:
		render_world.pause()


func _on_ui_load_selected() -> void:
	render_world.load_world(loaded_scene)


func _on_ui_reset_render() -> void:
	render_world.reset()
