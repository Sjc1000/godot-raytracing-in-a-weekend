extends Control

signal control_world


@export var raytrace_viewport: Viewport
@export var mouse_hide_distance: float = 10.0
@onready var sidebar: MarginContainer = %Sidebar
@onready var panel_container: PanelContainer = %PanelContainer

@onready var origin := position
@onready var hide_anchor: Control = %HideAnchor





func _on_snapshot_pressed() -> void:
	var img := raytrace_viewport.get_texture().get_image()
	var user_data := DirAccess.open("user://")
	if not user_data.dir_exists("screenshots"):
		user_data.make_dir("screenshots")
	img.save_png("user://screenshots/snapshot.png")


func _on_control_world_pressed() -> void:
	control_world.emit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
