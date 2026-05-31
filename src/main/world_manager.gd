extends Node3D
class_name WorldManager

@export var scene_anchor: Node3D
@export var ui_anchor: PanelContainer
@export var render_world: SubViewportContainer
@onready var ui: Control = %Ui


var world_enabled := true:
	set(new):
		world_enabled = new
		update_world()


func _ready() -> void:
	update_world()



func _process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_render_world"):
		world_enabled = not world_enabled

func get_active_scene() -> Node3D:
	return scene_anchor.get_child(0)

func update_world() -> void:
	#print("enabled: ", world_enabled)
	if world_enabled:
		ui_anchor.hide()
		render_world.hide()
		scene_anchor.show()
		scene_anchor.process_mode = Node.PROCESS_MODE_INHERIT
		ui_anchor.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		ui_anchor.show()
		render_world.show()
		scene_anchor.hide()
		ui_anchor.process_mode = Node.PROCESS_MODE_INHERIT
		scene_anchor.process_mode = Node.PROCESS_MODE_DISABLED


func _on_ui_control_world() -> void:
	world_enabled = not world_enabled
