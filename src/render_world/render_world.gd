extends SubViewportContainer
class_name RenderWorld


@export var render_viewport: SubViewport
@export var render_target: RenderTarget
@export var render_settings: RenderSettings
@export var camera_settings: CameraSettings


@onready var object_information: ObjectUniforms = %object_information
@onready var camera_information: CameraUniforms = %camera_information
@onready var render_settings_node: RenderSettingsUniforms = %render_settings


#var paused: bool = true
#var stopped: bool = true
@export var status := WorldStatusResource.new()


func _ready() -> void:
	render_target.counts = status.counts
	
	render_settings.changed.connect(_on_render_settings_changed)
	_on_render_settings_changed()
	
	camera_information.camera_settings = camera_settings
	camera_settings.changed.connect(reset)
	
	pause()


func load_world(anchor: Node3D) -> void:
	object_information.load_world(anchor)
	camera_information.load_world(anchor)


func start() -> void:
	status.stopped = false
	unpause()


func pause() -> void:
	render_viewport.process_mode = Node.PROCESS_MODE_DISABLED
	render_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	render_target.process_mode = Node.PROCESS_MODE_DISABLED
	status.paused = true


func unpause() -> void:
	render_viewport.process_mode = Node.PROCESS_MODE_ALWAYS
	render_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	render_target.process_mode = Node.PROCESS_MODE_ALWAYS
	status.paused = false


func reset() -> void:
	status.counts.rendered_frames = 0


func stop() -> void:
	status.stopped = true
	reset()
	pause()


func is_paused() -> bool:
	return status.paused


func is_stopped() -> bool:
	return status.stopped


func clear() -> void:
	render_viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE


func _on_render_settings_changed() -> void:
	reset()
	render_settings_node.update_settings(render_settings)
