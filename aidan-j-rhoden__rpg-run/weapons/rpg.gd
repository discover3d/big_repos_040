extends Node3D
const ROCKET = preload("res://weapons/rocket.tscn")

@export var picked_up: bool = false

func _ready() -> void:
	if not picked_up:
		$AnimationPlayer.play("spin")


func fire() -> void:
	$GPUParticles3D.emitting = true
	var rocket = ROCKET.instantiate()
	rocket.picked_up = true
	rocket.launched = true
	add_child(rocket)
	rocket.top_level = true
	rocket.global_position = global_position
	rocket.global_rotation = global_rotation
	rocket.fire()


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and not picked_up:
		picked_up = true
		body.pick_up("rpg")
		queue_free()
