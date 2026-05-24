extends Control

@export var raytrace_viewport: Viewport
@export var mouse_hide_distance: float = 10.0
@onready var sidebar: MarginContainer = %Sidebar
@onready var panel_container: PanelContainer = %PanelContainer

@onready var hide_timer: Timer = %HideTimer

@onready var origin := position

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if not visible:
			show_ui()
		hide_timer.start()


func hide_ui() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func show_ui() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_snapshot_pressed() -> void:
	var img := raytrace_viewport.get_texture().get_image()
	var user_data := DirAccess.open("user://")
	if not user_data.dir_exists("screenshots"):
		user_data.make_dir("screenshots")
	img.save_png("user://screenshots/snapshot.png")


func _on_hide_timer_timeout() -> void:
	hide_ui()
