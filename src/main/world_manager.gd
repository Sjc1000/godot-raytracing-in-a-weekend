extends Node3D


@export var scene_anchor: Node3D
@export var ui_anchor: PanelContainer
@export var render_world: SubViewportContainer


var world_enabled := true:
	set(new):
		world_enabled = new
		update_world()


func _ready() -> void:
	update_world()


func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("toggle_render_world"):
		world_enabled = not world_enabled


func update_world() -> void:
	if world_enabled:
		scene_anchor.process_mode = Node.PROCESS_MODE_INHERIT
		ui_anchor.process_mode = Node.PROCESS_MODE_DISABLED
		ui_anchor.hide()
		render_world.hide()
		scene_anchor.show()
	else:
		scene_anchor.process_mode = Node.PROCESS_MODE_DISABLED
		ui_anchor.process_mode = Node.PROCESS_MODE_INHERIT
		ui_anchor.show()
		render_world.show()
		scene_anchor.hide()
