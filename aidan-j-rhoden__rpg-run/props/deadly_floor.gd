extends CSGBox3D
class_name Deadly

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.die()
