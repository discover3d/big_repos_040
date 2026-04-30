extends CharacterBody3D

## Camera stuff
@onready var cam_mount: Node3D = $CamMount
@onready var animation_player: AnimationPlayer = $Visuals/mixamo_base/AnimationPlayer
@onready var animation_tree: AnimationTree = $Visuals/mixamo_base/AnimationTree

@onready var visuals: Node3D = $Visuals

@onready var timer = $WinCanvas/ColorRect/VBoxContainer/MarginContainer3/HBoxContainer/time

## Weapons stuff
var rocket_count: int = 0

@onready var rpg_spawn_pos: Node3D = $Visuals/mixamo_base/Armature/Skeleton3D/BoneAttachment3D/rpg
@onready var rocket_spawn_pos: Node3D = $Visuals/mixamo_base/Armature/Skeleton3D/BoneAttachment3D2/rocket

@onready var RPG = preload("res://weapons/rpg.tscn")
@onready var ROCKET = preload("res://weapons/rocket.tscn")

const JUMP_VELOCITY = 4.5

var SPEED = 1.75
var walk_speed:float = 1.75
var run_speed: float = 3.9
var running: bool = false
var locked: bool = false
var aiming: bool = false
var dead: bool = false
var won: bool = false
var finished: bool = false

var time: float = 0.0

@export var senstivity_h:float = 0.2
@export var senstivity_v:float = 0.2

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#Engine.time_scale = 0.25


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var rot_modifier = 1.0
		if won or dead:
			rot_modifier = 0.1
		rotate_y(deg_to_rad(-event.relative.x * senstivity_h * rot_modifier))
		if not aiming:
			visuals.rotate_y(deg_to_rad(event.relative.x * senstivity_h * rot_modifier))
		else:
			visuals.global_rotation.y = global_rotation.y
		cam_mount.rotate_x(deg_to_rad(-event.relative.y * senstivity_v * rot_modifier))

	if Input.is_action_just_pressed("escape") and not finished:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			$PauseCanvas.show()
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			$PauseCanvas.hide()

	if Input.is_action_pressed("aim") and not dead and not won:
		aiming = true
	else:
		aiming = false

	if (dead or won or finished) and Input.is_action_just_pressed("restart"):
		restart()
	if (dead or won or finished) and Input.is_action_just_pressed("quit"):
		get_tree().quit()
	if won and Input.is_action_just_pressed("next_level"):
		next_level()


func _physics_process(delta: float) -> void:
	if not dead and not won:
		time += delta

		if not animation_tree["parameters/kick/active"]:
			locked = false

		if Input.is_action_just_pressed("kick") and is_on_floor():
			if not animation_tree["parameters/kick/active"]:
				locked = true
				animation_tree["parameters/kick/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		if Input.is_action_just_pressed("shoot") and len(rpg_spawn_pos.get_children()) > 0 and rocket_count > 0:
			if not animation_tree["parameters/fire/active"]:
				animation_tree["parameters/fire/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

		if Input.is_action_pressed("sprint"):
			SPEED = run_speed
			running = true
		else:
			SPEED = walk_speed
			running = false

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	if not dead and not won:
		# Handle jump.
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			if not animation_tree["parameters/jump/active"]:
				animation_tree["parameters/jump/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

		# Get the input direction and handle the movement/deceleration.
		# As good practice, you should replace UI actions with custom gameplay actions.
		var input_dir := Input.get_vector("left", "right", "forward", "back")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			if not locked:
				if is_on_floor():
					if running:
						if animation_tree["parameters/state/current_state"] != "running":
							animation_tree["parameters/state/transition_request"] = "run"
					else:
						if animation_tree["parameters/state/current_state"] != "walking":
							animation_tree["parameters/state/transition_request"] = "walk"

				visuals.look_at(position + direction)

			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			if not locked and is_on_floor():
				if animation_tree["parameters/state/current_state"] != "idle":
					animation_tree["parameters/state/transition_request"] = "idle"

			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	if not locked:
		move_and_slide()

	if global_position.y < get_parent().lowest_point and not dead:
		die()


func pick_up(type):
	if type == "rpg":
		var weapon = RPG.instantiate()
		weapon.picked_up = true
		rpg_spawn_pos.add_child(weapon)
	elif type == "rocket":
		var weapon = ROCKET.instantiate()
		weapon.picked_up = true
		rocket_spawn_pos.add_child(weapon)
		weapon.rotation_degrees.y = rocket_count * 10
		weapon.position.x = rocket_count * -0.05
		rocket_count += 1


func fire():
	rpg_spawn_pos.get_children()[0].fire()
	rocket_spawn_pos.get_children()[-1].queue_free()
	rocket_count -= 1


func restart():
	get_parent().get_parent().get_parent().get_node("Menu").load_level(Globals.current_level)


func next_level():
	if Globals.current_level + 1 == len(Globals.level_data):
		win_finished()
		return
	get_parent().get_parent().get_parent().get_node("Menu").load_level(Globals.current_level + 1)


func win():
	won = true
	$WinCanvas.show()
	$WinCanvas/AnimationPlayer.play("fade")
	timer.text = str(floor(time/60)) + ":" + str(snapped(time, 0.001) - snapped(floorf(time/60.0) * 60, 0.001))


func die():
	if not dead:
		dead = true
		$DeathCanvas.show()
		$DeathCanvas/AnimationPlayer.play("fade")
		animation_tree["parameters/Health/transition_request"] = "not alive"


func win_finished():
	if not finished:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		finished = true
		$FinshedLayer.show()
		$FinshedLayer/AnimationPlayer.play("Fade")


func _on_menu_pressed() -> void:
	get_node("/root/Main/Menu/UI").show()
	get_node("/root/Main/Level").get_child(0).queue_free()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_restart_pressed() -> void:
	get_node("/root/Main/Menu").load_level(Globals.current_level)
