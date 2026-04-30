extends Node3D

var camrot_h: float = 0.0
var camrot_v: float = 0.0
var cam_v_max: float = 50.0
var cam_v_min: float = -85.0
var h_sensitivity: float = 0.1
var v_sensitivity: float = 0.1
var h_acceleration: float = 30.0
var v_acceleration: float = 30.0
var controller_multiplier = 20.0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camrot_h += -event.relative.x * h_sensitivity
		camrot_v += -event.relative.y * v_sensitivity

	if Input.is_action_just_pressed("escape"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta):
	camrot_h += (Input.get_action_strength("joy_right") - Input.get_action_strength("joy_left")) * h_sensitivity * controller_multiplier
	camrot_v += (Input.get_action_strength("joy_up") - Input.get_action_strength("joy_down")) * v_sensitivity * controller_multiplier

	camrot_v = clamp(camrot_v, cam_v_min, cam_v_max)

	$H.rotation_degrees.y = lerp($H.rotation_degrees.y, camrot_h, delta * h_acceleration)
	$H/V.rotation_degrees.x = lerp($H/V.rotation_degrees.x, camrot_v, delta * v_acceleration)
