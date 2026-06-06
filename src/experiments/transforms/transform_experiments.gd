extends Node3D


@export var target: Node3D

@export var sub_position: Node3D
@export var sub_direction: Node3D
@export var enable_rotation: bool = false


var camera: Camera3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera = get_viewport().get_camera_3d()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if enable_rotation:
		target.rotate(Vector3.FORWARD, 1.0 * delta)
	
	var local := target.global_transform.inverse()
	var projection := Projection(local)
	
	var forwards := -camera.global_basis.z
	var glob_pos := camera.global_position
	
	var direction := projection * Vector4(forwards.x, forwards.y, forwards.z, 0.0)
	var pos := projection * Vector4(glob_pos.x, glob_pos.y, glob_pos.z, 1.0)
	
	sub_position.global_position = Vector3(pos.x, pos.y, pos.z)
	sub_position.look_at(sub_position.global_position + Vector3(direction.x, direction.y, direction.z) * 3.0)
