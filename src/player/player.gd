extends CharacterBody3D

@onready var h_gimbal: Node3D = %HGimbal
@onready var v_gimbal: Node3D = %VGimbal
@onready var camera_3d: Camera3D = %Camera3D



const SPEED = 0.5
const JUMP_VELOCITY = 4.5


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		h_gimbal.rotate_y(-event.relative.x * 0.002)
		v_gimbal.rotate_x(-event.relative.y * 0.0015)
		v_gimbal.rotation.x = clamp(v_gimbal.rotation.x , -PI/2, PI/2)


func _physics_process(_delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (camera_3d.global_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		velocity.y = direction.y * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		velocity.y = move_toward(velocity.y, 0, SPEED)

	move_and_slide()
