extends Control

signal control_world


@export var raytrace_viewport: Viewport
@export var mouse_hide_distance: float = 10.0
@export var world_manager: WorldManager

@onready var sidebar: MarginContainer = %Sidebar
@onready var panel_container: PanelContainer = %PanelContainer

@onready var origin := position
@onready var hide_anchor: Control = %HideAnchor



func _on_snapshot_pressed() -> void:
	var scene := world_manager.get_active_scene()
	var img := raytrace_viewport.get_texture().get_image()
	var path := "screenshots/%s" % [scene.name]
	
	var user_data := DirAccess.open("user://")
	if not user_data.dir_exists(path):
		user_data.make_dir_recursive(path)
	
	var time := int(Time.get_unix_time_from_system())
	img.save_png("user://%s/snapshot_%d.png" % [path, time])


func _on_control_world_pressed() -> void:
	control_world.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
