extends PanelContainer
class_name RenderingMenu


signal start_tracing()
signal stop_tracing()

signal pause_tracing()
signal unpause_tracing()

signal toggle_fullscreen()
signal screenshot()

signal control_world()
signal exit()


@export var render_output: TextureRect
@export var render_settings_ui: RenderSettingsContainer
@export var camera_settings_ui: CameraSettingsContainer

@onready var stop_tracing_ui: Button = %StopTracing
@onready var toggle_pause_ui: Button = %TogglePause
@onready var start_tracing_ui: Button = %StartTracing


func reset_render_output() -> void:
	render_output.texture = CanvasTexture.new()


func stop() -> void:
	stop_tracing_ui.disabled = true
	toggle_pause_ui.disabled = true
	start_tracing_ui.disabled = false


func start() -> void:
	stop_tracing_ui.disabled = false
	toggle_pause_ui.disabled = false
	start_tracing_ui.disabled = true


func _on_back_pressed() -> void:
	exit.emit()


func _on_start_tracing_pressed() -> void:
	start()
	start_tracing.emit()


func _on_stop_tracing_pressed() -> void:
	stop()
	stop_tracing.emit()


func _on_toggle_pause_toggled(toggled_on: bool) -> void:
	if toggled_on:
		pause_tracing.emit()
	else:
		unpause_tracing.emit()


func _on_toggle_fullscreen_pressed() -> void:
	toggle_fullscreen.emit()


func _on_control_world_pressed() -> void:
	control_world.emit()


func _on_screenshot_pressed() -> void:
	screenshot.emit()
