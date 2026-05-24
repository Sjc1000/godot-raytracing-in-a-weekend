extends CharacterBody3D


@onready var h_gimbal: Node3D = %HGimbal
@onready var v_gimbal: Node3D = %VGimbal
@onready var camera_3d: Camera3D = %Camera3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5

func _ready() -> void:
	update_mouse_mode()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		h_gimbal.rotate_y(-event.relative.x * 0.002)
		v_gimbal.rotate_x(-event.relative.y * 0.0015)
		v_gimbal.rotation.x = clamp(v_gimbal.rotation.x , -PI/2, PI/2)


func _physics_process(_delta: float) -> void:	
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var updown := Input.get_axis("move_down", "move_up")
	var direction := (camera_3d.global_basis * Vector3(input_dir.x, updown, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		velocity.y = direction.y * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)

	#print(velocity)
	move_and_slide()


func _on_visibility_changed() -> void:
	update_mouse_mode()


func update_mouse_mode() -> void:
	if is_visible_in_tree():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
