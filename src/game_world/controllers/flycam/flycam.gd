extends CharacterBody3D


@onready var h_gimbal: Node3D = %HGimbal
@onready var v_gimbal: Node3D = %VGimbal
@onready var camera_3d: Camera3D = %Camera3D
@export var speed = 5.0

const MAX_SPEED := 10.0
const MIN_SPEED := 0.1

const JUMP_VELOCITY = 40.5


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		h_gimbal.rotate_y(-event.relative.x * 0.002)
		v_gimbal.rotate_x(-event.relative.y * 0.0015)
		v_gimbal.rotation.x = clamp(v_gimbal.rotation.x , -PI/2, PI/2)
		get_viewport().set_input_as_handled()
	
	if event is InputEvent:
		if event.is_action_pressed("flyspeed_up"):
			speed += 0.1
			speed = clampf(speed, MIN_SPEED, MAX_SPEED)
			get_viewport().set_input_as_handled()
		
		elif event.is_action_pressed("flyspeed_down"):
			speed -= 0.1
			speed = clampf(speed, MIN_SPEED, MAX_SPEED)
			get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var updown := Input.get_axis("move_down", "move_up")
	var direction := (camera_3d.global_basis * Vector3(input_dir.x, updown, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		velocity.y = direction.y * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)
		velocity.y = move_toward(velocity.y, 0, speed)


	#print(velocity)
	move_and_slide()


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#elif what == NOTIFICATION_PAUSED:
		#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
