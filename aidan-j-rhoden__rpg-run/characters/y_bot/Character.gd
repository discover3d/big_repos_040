extends CharacterBody3D

@onready var visuals: Node3D = $Visuals
@onready var camera_base: Node3D = $CameraBase
@onready var h_rot: Node3D = $CameraBase/H
@onready var v_rot: Node3D = $CameraBase/H/V
@onready var roll_timer: Timer = $"Roll Timer"
@onready var animation_tree: AnimationTree = $AnimationTree

var strafe_dir: Vector3 = Vector3.ZERO
var strafe: Vector3 = Vector3.ZERO

const GRAVITY: float = 15
var weight_on_ground = 4

## Animation strings
var weapon_blend: String = "parameters/weapon_blend/blend_amount"
var aim_transition: String = "parameters/Aim Transition/transition_request"
var aim_state: String = "parameters/Aim Transition/current_state"
var walk_blend: String = "parameters/Walk/blend_position"
var iwr_blend: String = "parameters/IWR_blend/blend_amount"
var cs_transition: String = "parameters/CS_transition/transition_request"
var crouch_iw_blend: String = "parameters/cw_blend/blend_amount"
var ag_transition: String = "parameters/ag_transition/transition_request"
var jump_blend: String = "parameters/JumpBlend/blend_position"
var ag_weapon_transition: String = "parameters/ag_weapon/transition_request"

## Movement settings
var new_velocity: Vector3 = Vector3.ZERO
var direction: Vector3 = Vector3.BACK
var movement_speed = 0.0
var acceleration: float = 5.0
var rotation_accel: float = 15.0
var roll_magnitude: float = 2.0
var jump_magnitude: float = 5.5
var velocity_vector: Vector3 = Vector3.ZERO

var vertical_velocity: float = 0.0
var crouch_speed: float = 1.0
var walk_speed: float = 1.6
var run_speed: float = 5.8
var sprint_toggle: bool = false # Set to true if you want a toggle sprint system
var sprinting: bool = false
var aim_turn: float = 0.0
var crouched: bool = false

## Weapon Settings
var weapon_blend_target = 0.0

func _ready() -> void:
	#Engine.time_scale = 0.25
	direction = Vector3.FORWARD.rotated(Vector3.UP, $CameraBase/H.global_transform.basis.get_euler().y)


func _input(event: InputEvent) -> void:
	# Update mouse motion
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		aim_turn = -event.relative.x * 0.015

	if sprint_toggle:
		if event.is_action_pressed("sprint"):
			sprinting = not sprinting
	else:
		sprinting = Input.is_action_pressed("sprint")

	if Input.is_action_just_pressed("holster"):
		weapon_blend_target = 1 - weapon_blend_target

	if Input.is_action_just_pressed("quit"):
		get_tree().quit()


func _physics_process(delta: float) -> void:
	if not roll_timer.is_stopped():
		acceleration = 0.5
	else:
		acceleration = 8.0

	if Input.is_action_pressed("aim") and weapon_blend_target == 1:
		animation_tree[aim_transition] = "Aiming"
	else:
		animation_tree[aim_transition] = "Not Aiming"

	# Get the input direction and handle the movement/deceleration.
	if (
		Input.is_action_pressed("forward") or Input.is_action_pressed("back") or
		Input.is_action_pressed("left") or Input.is_action_pressed("right")
	) and roll_timer.is_stopped():
		direction = Vector3(
			Input.get_action_strength("right") - Input.get_action_strength("left"),
			0,
			Input.get_action_strength("back") - Input.get_action_strength("forward")
		)
		strafe_dir = direction
		direction = direction.rotated(Vector3.UP, h_rot.global_transform.basis.get_euler().y).normalized()
		if not crouched:
			if sprinting and animation_tree[aim_state] != "Aiming":
				movement_speed = run_speed
			else:
				movement_speed = walk_speed
		else:
			movement_speed = crouch_speed
	else:
		movement_speed = 0.0
		strafe_dir = Vector3.ZERO
		if animation_tree[aim_state] == "Aiming":
			direction = -h_rot.global_transform.basis.z

	new_velocity = lerp(new_velocity, direction * movement_speed, delta * acceleration)
	velocity = new_velocity + Vector3.UP * vertical_velocity - get_floor_normal() * weight_on_ground
	move_and_slide()

	if not is_on_floor():
		vertical_velocity -= GRAVITY * delta
	else:
		if vertical_velocity < -10:
			roll()
		vertical_velocity = 0.0

	if animation_tree[aim_state] == "Not Aiming":
		visuals.rotation.y = lerp_angle(visuals.rotation.y, atan2(-direction.x, -direction.z), delta * rotation_accel)
	else:
		visuals.rotation.y = lerp_angle(visuals.rotation.y, h_rot.global_transform.basis.get_euler().y, delta * rotation_accel)

	## Animation Stuff
	strafe = lerp(strafe, strafe_dir + Vector3.RIGHT * aim_turn, delta * acceleration)

	if animation_tree[aim_state] == "Aiming":
		animation_tree[walk_blend] = Vector2(strafe.x, -strafe.z)
		animation_tree["parameters/crouch_walk/blend_position"] = Vector2(strafe.x, -strafe.z)
	else:
		animation_tree[walk_blend] = Vector2(0, 1)
		animation_tree["parameters/crouch_walk/blend_position"] = Vector2(0, 1)

	var iw_blend = (new_velocity.length() - walk_speed) / walk_speed
	var wr_blend = (new_velocity.length() - walk_speed) / (run_speed - walk_speed)
	if new_velocity.length() <= walk_speed:
		animation_tree[iwr_blend] = clamp(iw_blend, -1, 0)
	else:
		animation_tree[iwr_blend] = clamp(wr_blend, 0, 1)

	aim_turn = 0.0

	if is_on_floor():
		animation_tree[ag_transition] = "on_ground"
		if not animation_tree["parameters/Roll/active"]:
			if Input.is_action_just_pressed("jump") and not crouched:
				vertical_velocity = jump_magnitude
			if Input.is_action_just_pressed("roll"):
				roll()
			if Input.is_action_just_pressed("crouch"):
				if not crouched:
					animation_tree[cs_transition] = "crouch"
					crouched = true
				else:
					animation_tree[cs_transition] = "stand"
					crouched = false
			if crouched:
				animation_tree[ag_weapon_transition] = "air"
			else:
				animation_tree[ag_weapon_transition] = "ground"
	else:
		animation_tree[ag_transition] = "on_air"
		animation_tree[jump_blend] = lerp(animation_tree[jump_blend], vertical_velocity/jump_magnitude, delta * 10)

	animation_tree[crouch_iw_blend] = velocity.length()/crouch_speed
	animation_tree[weapon_blend] = lerp(animation_tree[weapon_blend], weapon_blend_target, delta * 8)


func roll() -> void:
	animation_tree["parameters/Roll/request"] = 1
	roll_timer.start()
	new_velocity = (direction - get_floor_normal()) * roll_magnitude
