extends Node3D

func explode() -> void:
	$AnimationPlayer.play("light")
	for child in $Particles.get_children():
		child.emitting = true
