extends Node3D
@onready var animation_player: AnimationPlayer = $rocket/AnimationPlayer

@onready var explosion = preload("res://weapons/explosion.tscn")
@onready var HOLE = preload("res://weapons/hole.tscn")

@export var launched: bool = false
@export var exploded: bool = false
@export var picked_up: bool = false

@onready var previous_position: Vector3 = $rocket/booster/engine/Cylinder.global_position

func fire() -> void:
	animation_player.play("boosterAction")


func explode(pos) -> void:
	var efx = explosion.instantiate()
	add_child(efx)
	efx.global_position = pos
	efx.global_rotation.x = 0
	efx.global_rotation.z = 0
	efx.explode()
	await get_tree().create_timer(10).timeout
	queue_free()


func _physics_process(_delta: float) -> void:
		if not exploded and launched:
			var space_state = get_world_3d().direct_space_state
			var from = previous_position
			var to = $rocket/booster/engine/Cylinder.global_transform.origin
			var query = PhysicsRayQueryParameters3D.create(from, to)
			query.set_exclude([self])
			query.collide_with_bodies = true
			var result = space_state.intersect_ray(query)
			previous_position = $rocket/booster/engine/Cylinder.global_transform.origin

			if result and result.collider is not CharacterBody3D:
				exploded = true
				animation_player.pause()
				$rocket.hide()

				var hole = HOLE.instantiate()
				result.collider.add_child(hole)
				hole.global_position = result.get("position")
				var normal = result.get("normal")
				hole.look_at(hole.global_position + normal, Vector3.BACK)
				explode(result.position)


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and not picked_up:
		body.pick_up("rocket")
		queue_free()
